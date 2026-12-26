#!/usr/bin/env python3
"""satprep store finish: images, build attach, submit Apple+Play, verify matrix."""
import hashlib, json, os, sys, time, urllib.request, urllib.error
PKG="com.roidnet.satprep"; APP="6848824515"; MODE=sys.argv[1] if len(sys.argv)>1 else "verify"
import jwt
def asc_tok():
    now=int(time.time())
    return jwt.encode({"iss":os.environ["ASC_ISSUER_ID"],"iat":now,"exp":now+1200,"aud":"appstoreconnect-v1"},
      os.environ["ASC_KEY_P8"],algorithm="ES256",headers={"kid":os.environ["ASC_KEY_ID"],"typ":"JWT"})
TOK=asc_tok()
def asc(method,path,body=None):
    data=json.dumps(body).encode() if body is not None else None
    r=urllib.request.Request("https://api.appstoreconnect.apple.com"+path,data=data,method=method,
        headers={"Authorization":f"Bearer {TOK}","Content-Type":"application/json"})
    try:
        with urllib.request.urlopen(r,timeout=90) as x:
            b=x.read(); return x.status,(json.loads(b) if b else {})
    except urllib.error.HTTPError as e:
        b=e.read().decode()
        try: return e.code,json.loads(b)
        except Exception: return e.code,{"raw":b[:600]}
def version():
    s,d=asc("GET",f"/v1/apps/{APP}/appStoreVersions?limit=5")
    return d["data"][0]
AR_DIGITS=str.maketrans("٠١٢٣٤٥٦٧٨٩","0123456789")
def fix_texts():
    v=version(); vid=v["id"]
    s,d=asc("GET",f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=50")
    for l in d["data"]:
        desc=l["attributes"].get("description") or ""
        fixed=desc.translate(AR_DIGITS)
        if fixed!=desc:
            s2,d2=asc("PATCH",f"/v1/appStoreVersionLocalizations/{l['id']}",
              {"data":{"type":"appStoreVersionLocalizations","id":l["id"],"attributes":{"description":fixed}}})
            print("desc digits fixed",l["attributes"]["locale"],s2)
    s,d=asc("GET",f"/v1/apps/{APP}/appInfos?limit=5")
    for ai in d["data"]:
        s,d2=asc("GET",f"/v1/appInfos/{ai['id']}/appInfoLocalizations?limit=50")
        for l in d2["data"]:
            sub=l["attributes"].get("subtitle") or ""
            fixed=sub.translate(AR_DIGITS)
            if fixed!=sub:
                s3,_=asc("PATCH",f"/v1/appInfoLocalizations/{l['id']}",
                  {"data":{"type":"appInfoLocalizations","id":l["id"],"attributes":{"subtitle":fixed}}})
                print("subtitle digits fixed",l["attributes"]["locale"],s3,fixed)
def upload_screenshot(set_id,path):
    data=open(path,"rb").read(); name=os.path.basename(path)
    s,d=asc("POST","/v1/appScreenshots",{"data":{"type":"appScreenshots",
      "attributes":{"fileName":name,"fileSize":len(data)},
      "relationships":{"appScreenshotSet":{"data":{"type":"appScreenshotSets","id":set_id}}}}})
    if s>=400: print("reserve FAIL",path,s,json.dumps(d)[:400]); return False
    sid=d["data"]["id"]; ops=d["data"]["attributes"]["uploadOperations"]
    for op in ops:
        chunk=data[op["offset"]:op["offset"]+op["length"]]
        r=urllib.request.Request(op["url"],data=chunk,method=op["method"],
            headers={h["name"]:h["value"] for h in op["requestHeaders"]})
        with urllib.request.urlopen(r,timeout=120) as x: x.read()
    md5=hashlib.md5(data).hexdigest()
    s,d=asc("PATCH",f"/v1/appScreenshots/{sid}",{"data":{"type":"appScreenshots","id":sid,
      "attributes":{"uploaded":True,"sourceFileChecksum":md5}}})
    print("uploaded",path,s)
    return s<400
def apple_images():
    v=version(); vid=v["id"]; print("version",v["attributes"]["versionString"],v["attributes"]["appStoreState"])
    s,d=asc("GET",f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=50")
    locmap={"en-US":"en","ar-SA":"ar","es-MX":"es"}
    for l in d["data"]:
        loc=l["attributes"]["locale"]; short=locmap[loc]
        s,sets=asc("GET",f"/v1/appStoreVersionLocalizations/{l['id']}/appScreenshotSets?limit=20")
        have={x["attributes"]["screenshotDisplayType"]:x["id"] for x in sets["data"]}
        for dtype,subdir in (("APP_IPHONE_67","apple-iphone"),("APP_IPAD_PRO_3GEN_129","apple-ipad")):
            if dtype not in have:
                s2,d2=asc("POST","/v1/appScreenshotSets",{"data":{"type":"appScreenshotSets",
                  "attributes":{"screenshotDisplayType":dtype},
                  "relationships":{"appStoreVersionLocalization":{"data":{"type":"appStoreVersionLocalizations","id":l["id"]}}}}})
                print("create set",loc,dtype,s2); have[dtype]=d2["data"]["id"]
            set_id=have[dtype]
            s2,old=asc("GET",f"/v1/appScreenshotSets/{set_id}/appScreenshots?limit=20")
            for o in old.get("data",[]):
                s3,_=asc("DELETE",f"/v1/appScreenshots/{o['id']}"); print("deleted old",loc,dtype,s3)
            for i in range(1,11):
                upload_screenshot(set_id,f"store/art/final/{short}/{subdir}/{i:02d}.png")
    # readback counts
    s,d=asc("GET",f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=50")
    for l in d["data"]:
        s,sets=asc("GET",f"/v1/appStoreVersionLocalizations/{l['id']}/appScreenshotSets?limit=20")
        for st in sets["data"]:
            s2,shots=asc("GET",f"/v1/appScreenshotSets/{st['id']}/appScreenshots?limit=20")
            states=[x["attributes"].get("assetDeliveryState",{}).get("state") for x in shots["data"]]
            print("READBACK",l["attributes"]["locale"],st["attributes"]["screenshotDisplayType"],len(shots["data"]),states)
def attach_and_notes():
    v=version(); vid=v["id"]
    s,d=asc("GET",f"/v1/builds?filter[app]={APP}&limit=10&sort=-uploadedDate")
    builds=[b for b in d["data"] if b["attributes"]["processingState"]=="VALID" and not b["attributes"]["expired"]]
    print("builds",[(b["attributes"]["version"],b["id"]) for b in builds])
    target=[b for b in builds if b["attributes"]["version"]=="6"]
    if not target: print("BUILD 6 NOT VALID YET"); return False
    b=target[0]
    s,d=asc("PATCH",f"/v1/appStoreVersions/{vid}/relationships/build",
      {"data":{"type":"builds","id":b["id"]}})
    print("attach build6",s,json.dumps(d)[:300])
    if v["attributes"].get("releaseType")!="AFTER_APPROVAL":
        s,d=asc("PATCH",f"/v1/appStoreVersions/{vid}",{"data":{"type":"appStoreVersions","id":vid,
          "attributes":{"releaseType":"AFTER_APPROVAL"}}}); print("releaseType",s)
    notes=open("docs/store/app-review-notes.txt").read()
    s,d=asc("GET",f"/v1/appStoreVersions/{vid}/appStoreReviewDetail")
    rd=d["data"]; a=rd["attributes"]
    s,d=asc("PATCH",f"/v1/appStoreReviewDetails/{rd['id']}",{"data":{"type":"appStoreReviewDetails","id":rd["id"],
      "attributes":{"notes":notes,"contactPhone":"+905510185488"}}})
    print("notes patch",s,"len",len(notes))
    s,d=asc("GET",f"/v1/appStoreVersions/{vid}/build")
    print("attached build readback",d["data"]["attributes"]["version"],d["data"]["attributes"]["processingState"])
    return True
def availability():
    s,d=asc("GET",f"/v2/appAvailabilities/{APP}/territoryAvailabilities?limit=200")
    items=d.get("data",[])
    print("availability",s,"territories",len(items),"available",sum(1 for x in items if x["attributes"].get("available")))
    return items
def submit_apple():
    if not attach_and_notes(): return
    availability()
    # free app pricing (required for submission)
    s,d=asc("GET",f"/v1/apps/{APP}/appPricePoints?filter[territory]=USA&limit=5")
    free=[x["id"] for x in d["data"] if float(x["attributes"]["customerPrice"])==0][0]
    s,d=asc("POST","/v1/appPriceSchedules",{"data":{"type":"appPriceSchedules",
      "relationships":{"app":{"data":{"type":"apps","id":APP}},
        "baseTerritory":{"data":{"type":"territories","id":"USA"}},
        "manualPrices":{"data":[{"type":"appPrices","id":"${price1}"}]}}},
      "included":[{"type":"appPrices","id":"${price1}","attributes":{"startDate":None},
        "relationships":{"appPricePoint":{"data":{"type":"appPricePoints","id":free}}}}]})
    print("price schedule free",s,json.dumps(d)[:300])
    v=version(); vid=v["id"]
    s,d=asc("GET",f"/v1/apps/{APP}/reviewSubmissions?limit=10&filter[state]=READY_FOR_REVIEW")
    if d.get("data"): sub=d["data"][0]["id"]; print("reuse submission",sub)
    else:
        s,d=asc("POST","/v1/reviewSubmissions",{"data":{"type":"reviewSubmissions",
          "attributes":{"platform":"IOS"},"relationships":{"app":{"data":{"type":"apps","id":APP}}}}})
        print("create submission",s,json.dumps(d)[:200]); sub=d["data"]["id"]
    items=[("appStoreVersion","appStoreVersions",vid)]
    s,d=asc("GET",f"/v1/apps/{APP}/subscriptionGroups?limit=5")
    for g in d["data"]:
        s2,d2=asc("GET",f"/v1/subscriptionGroups/{g['id']}/versions?limit=5")
        for ver in d2.get("data",[]): items.append(("subscriptionGroupVersion","subscriptionGroupVersions",ver["id"]))
        s2,d2=asc("GET",f"/v1/subscriptionGroups/{g['id']}/subscriptions?limit=50")
        for x in d2["data"]:
            if x["attributes"]["productId"].endswith("pro_yearly_offer") and x["attributes"].get("groupLevel")!=1:
                s4,d4=asc("PATCH",f"/v1/subscriptions/{x['id']}",{"data":{"type":"subscriptions","id":x["id"],"attributes":{"groupLevel":1}}})
                print("offer groupLevel->1",s4,json.dumps(d4)[:200])
            s3,d3=asc("GET",f"/v1/subscriptions/{x['id']}/versions?limit=5")
            for ver in d3.get("data",[]): items.append(("subscriptionVersion","subscriptionVersions",ver["id"]))
    s,d=asc("GET",f"/v1/apps/{APP}/inAppPurchasesV2?limit=50")
    for x in d["data"]:
        s3,d3=asc("GET",f"/v2/inAppPurchases/{x['id']}/versions?limit=5")
        for ver in d3.get("data",[]): items.append(("inAppPurchaseVersion","inAppPurchaseVersions",ver["id"]))
    for typ,plural,iid in items:
        s,d=asc("POST","/v1/reviewSubmissionItems",{"data":{"type":"reviewSubmissionItems",
          "relationships":{"reviewSubmission":{"data":{"type":"reviewSubmissions","id":sub}},
                           typ:{"data":{"type":plural,"id":iid}}}}})
        print("item",typ,iid,s,json.dumps(d)[:300] if s>=400 else "")
    s,d=asc("PATCH",f"/v1/reviewSubmissions/{sub}",{"data":{"type":"reviewSubmissions","id":sub,
      "attributes":{"submitted":True}}})
    print("SUBMIT",s,json.dumps(d)[:2500])
    time.sleep(5)
    s,d=asc("GET",f"/v1/reviewSubmissions/{sub}")
    print("submission readback",sub,d["data"]["attributes"])
    s,d=asc("GET",f"/v1/reviewSubmissions/{sub}/items?limit=50")
    for it in d.get("data",[]): print(" item state",it["attributes"])
    v=version(); print("version state",v["attributes"]["appStoreState"],v["attributes"]["releaseType"])
# ---------- Play ----------
def play_session():
    from google.oauth2 import service_account
    from google.auth.transport.requests import AuthorizedSession
    info=json.loads(os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"])
    creds=service_account.Credentials.from_service_account_info(info,scopes=["https://www.googleapis.com/auth/androidpublisher"])
    return AuthorizedSession(creds)
BASE=f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}"
UP=f"https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/{PKG}"
def play_submit():
    ps=play_session()
    r=ps.post(BASE+"/edits",json={}); eid=r.json()["id"]; print("edit",eid)
    listings={"en-US":"en-US","ar":"ar","es-419":"es-US"}
    for play_loc,fs_loc in listings.items():
        root=f"fastlane/metadata/android/{fs_loc}"
        body={"language":play_loc,"title":open(root+"/title.txt").read().strip(),
              "shortDescription":open(root+"/short_description.txt").read().strip(),
              "fullDescription":open(root+"/full_description.txt").read().strip()}
        r=ps.put(f"{BASE}/edits/{eid}/listings/{play_loc}",json=body)
        print("listing",play_loc,r.status_code,r.text[:200] if not r.ok else "")
    # images
    from PIL import Image
    icon="store/art/final/icon512.png"
    im=Image.open("assets/icons/icon.png").convert("RGB").resize((512,512)); im.save(icon)
    shortmap={"en-US":"en","ar":"ar","es-419":"es"}
    for play_loc,short in shortmap.items():
        sets=[("phoneScreenshots",f"store/art/final/{short}/play-phone",8),
              ("sevenInchScreenshots",f"store/art/final/{short}/play-7in",8),
              ("tenInchScreenshots",f"store/art/final/{short}/play-10in",8)]
        for img_type,path,count in sets:
            r=ps.delete(f"{BASE}/edits/{eid}/listings/{play_loc}/{img_type}")
            for i in range(1,count+1):
                p=f"{path}/{i:02d}.png"
                r=ps.post(f"{UP}/edits/{eid}/listings/{play_loc}/{img_type}?uploadType=media",
                          data=open(p,"rb").read(),headers={"Content-Type":"image/png"})
                print("img",play_loc,img_type,i,r.status_code)
        for img_type,p in (("featureGraphic",f"store/art/final/{short}/play-feature/feature.png"),("icon",icon)):
            ps.delete(f"{BASE}/edits/{eid}/listings/{play_loc}/{img_type}")
            r=ps.post(f"{UP}/edits/{eid}/listings/{play_loc}/{img_type}?uploadType=media",
                      data=open(p,"rb").read(),headers={"Content-Type":"image/png"})
            print("img",play_loc,img_type,r.status_code,r.text[:150] if not r.ok else "")
    # bundle
    aab="build/app/outputs/bundle/release/app-release.aab"
    r=ps.post(f"{UP}/edits/{eid}/bundles?uploadType=media",data=open(aab,"rb").read(),
              headers={"Content-Type":"application/octet-stream"})
    print("bundle upload",r.status_code,r.text[:300])
    code=str(r.json().get("versionCode"))
    notes={"en-US":"Score Quest map with Reading and Writing stations, worked solutions and word cards. Latin digits everywhere.",
           "ar":"خريطة مهمة النتيجة مع محطتي القراءة والكتابة وحلول مشروحة وبطاقات مفردات.",
           "es-419":"Mapa Misión Puntaje con estaciones de lectura y escritura, soluciones paso a paso y tarjetas."}
    body={"track":"production","releases":[{"name":"1.2.2","versionCodes":[code],"status":"completed",
      "releaseNotes":[{"language":k,"text":v} for k,v in notes.items()]}]}
    r=ps.put(f"{BASE}/edits/{eid}/tracks/production",json=body)
    print("track",r.status_code,r.text[:300])
    r=ps.post(f"{BASE}/edits/{eid}:validate"); print("validate",r.status_code,r.text[:300])
    r=ps.post(f"{BASE}/edits/{eid}:commit?changesNotSentForReview=false")
    print("COMMIT send",r.status_code,r.text[:400])
    if not r.ok:
        r=ps.post(f"{BASE}/edits/{eid}:commit"); print("COMMIT plain",r.status_code,r.text[:400])
    # readback
    r=ps.post(BASE+"/edits",json={}); eid2=r.json()["id"]
    r=ps.get(f"{BASE}/edits/{eid2}/tracks/production"); print("READBACK track",json.dumps(r.json())[:600])
    for loc in listings:
        for img in ("phoneScreenshots","sevenInchScreenshots","tenInchScreenshots","featureGraphic","icon"):
            r=ps.get(f"{BASE}/edits/{eid2}/listings/{loc}/{img}")
            print("READBACK",loc,img,len(r.json().get("images",[])) if r.ok else r.status_code)
    ps.delete(f"{BASE}/edits/{eid2}")
def verify():
    v=version(); print("ASC version",v["attributes"])
    s,d=asc("GET",f"/v1/appStoreVersions/{v['id']}/build")
    print("ASC build",d["data"]["attributes"]["version"],d["data"]["attributes"]["processingState"])
    availability()
    # Apple prices
    s,d=asc("GET",f"/v1/apps/{APP}/subscriptionGroups?limit=5")
    for g in d["data"]:
        s2,d2=asc("GET",f"/v1/subscriptionGroups/{g['id']}/versions?limit=5")
        for ver in d2.get("data",[]): items.append(("subscriptionGroupVersion","subscriptionGroupVersions",ver["id"]))
        s2,d2=asc("GET",f"/v1/subscriptionGroups/{g['id']}/subscriptions?limit=50")
        for x in d2["data"]:
            s3,d3=asc("GET",f"/v1/subscriptions/{x['id']}/prices?limit=200&include=subscriptionPricePoint")
            us=[p for p in d3.get("included",[]) if p["attributes"].get("territory")=="USA"]
            print("APPLE SUB",x["attributes"]["productId"],x["attributes"]["state"],
                  [p["attributes"].get("customerPrice") for p in us])
    s,d=asc("GET",f"/v1/apps/{APP}/inAppPurchasesV2?limit=50")
    for x in d["data"]:
        s2,d2=asc("GET",f"/v2/inAppPurchases/{x['id']}/iapPriceSchedule?include=manualPrices,automaticPrices")
        print("APPLE IAP",x["attributes"]["productId"],x["attributes"]["state"],"schedule",s2)
    ps=play_session()
    for kind in ("subscriptions","oneTimeProducts"):
        r=ps.get(f"{BASE}/{kind}")
        for i in r.json().get(kind,[]):
            us=None
            if kind=="subscriptions":
                for bp in i.get("basePlans",[]):
                    for rc_ in bp.get("regionalConfigs",[]):
                        if rc_["regionCode"]=="US": us=rc_["price"]
                    print("PLAY SUB",i["productId"],bp["basePlanId"],bp.get("state"),us)
            else:
                for po in i.get("purchaseOptions",[]):
                    for rc_ in po.get("regionalPricingAndAvailabilityConfigs",[]):
                        if rc_.get("regionCode")=="US": us=rc_.get("price")
                    print("PLAY IAP",i["productId"],po["purchaseOptionId"],po.get("state"),us)
    def rc(path):
        r=urllib.request.Request("https://api.revenuecat.com"+path,headers={"Authorization":"Bearer "+os.environ["REVENUECAT_DEV_KEY"]})
        with urllib.request.urlopen(r,timeout=60) as x: return json.loads(x.read())
    d=rc("/v2/projects/proj343b7443/products?limit=100")
    print("RC products",sorted(p["store_identifier"] for p in d["items"]))
    d=rc("/v2/projects/proj343b7443/entitlements/entlb1c69e3acc/products?limit=100")
    print("RC entitlement products",len(d.get("items",[])),sorted(p["store_identifier"] for p in d.get("items",[])))
    for off in ("ofrng2eb50f466d","ofrngf7f045606c"):
        d=rc(f"/v2/projects/proj343b7443/offerings/{off}/packages?limit=50")
        print("RC offering",off,[(p["lookup_key"],[x["store_identifier"] for x in p.get("products",[])]) for p in d.get("items",[])])

def diag():
    v=version(); vid=v["id"]; print("VERSION",vid,v["attributes"])
    s,d=asc("GET",f"/v1/apps/{APP}/appInfos?limit=5")
    for ai in d.get("data",[]):
        print("APPINFO",ai["id"],ai["attributes"])
        s2,d2=asc("GET",f"/v1/appInfos/{ai['id']}/ageRatingDeclaration")
        print("AGERATING",s2,json.dumps(d2)[:500])
        s2,d2=asc("GET",f"/v1/appInfos/{ai['id']}/primaryCategory")
        print("CATEGORY",s2,json.dumps(d2)[:300])
    s,d=asc("GET",f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=50")
    for l in d.get("data",[]):
        a=l["attributes"]; print("LOC",a.get("locale"),{k:(len(v) if isinstance(v,str) else v) for k,v in a.items()})
    s,d=asc("GET",f"/v1/apps/{APP}/reviewSubmissions?limit=10")
    for r in d.get("data",[]): print("SUBMISSION",r["id"],r["attributes"])
    s,d=asc("GET",f"/v1/appStoreVersions/{vid}/appStoreReviewDetail")
    print("REVIEWDETAIL",s,json.dumps(d)[:600])
    s,d=asc("GET",f"/v1/apps/{APP}/appPriceSchedule")
    print("PRICESCHEDULE",s,json.dumps(d)[:300])
    r=urllib.request.Request("https://api.revenuecat.com/v2/projects/proj343b7443/apps",headers={"Authorization":"Bearer "+os.environ["REVENUECAT_DEV_KEY"]})
    apps=json.loads(urllib.request.urlopen(r).read())["items"]

    s,d=asc("GET",f"/v1/apps/{APP}")
    print("APP",s,d.get("data",{}).get("attributes"))
    sub="a2ee1b73-e8e7-4ffa-b9b4-ce95b6fd5f45"
    s,d=asc("POST","/v1/reviewSubmissionItems",{"data":{"type":"reviewSubmissionItems",
      "relationships":{"reviewSubmission":{"data":{"type":"reviewSubmissions","id":sub}},
                       "appStoreVersion":{"data":{"type":"appStoreVersions","id":vid}}}}})
    print("ADDVERSION",s,json.dumps(d)[:1200])
    for a in apps: print("RCNESTED",a["id"],{k:(sorted(v.keys()) if isinstance(v,dict) else v) for k,v in a.items() if k not in ("id","name","object","project_id","created_at")})

    for path in ("/v2/projects/proj343b7443/apps/app696e3da94c/public_api_keys","/v2/projects/proj343b7443/apps/app696e3da94c/api_keys","/v2/projects/proj343b7443/api_keys"):
        try:
            r=urllib.request.Request("https://api.revenuecat.com"+path,headers={"Authorization":"Bearer "+os.environ["REVENUECAT_DEV_KEY"]})
            d=json.loads(urllib.request.urlopen(r).read())
            print("RCKEYS",path,json.dumps(d)[:400].replace("goog_","goog_***"))
        except Exception as e: print("RCKEYS",path,"ERR",e)
    s,d=asc("GET",f"/v1/apps/{APP}/appPricePoints?filter[territory]=USA&limit=5")
    print("PRICEPOINTS",s,[(x["id"],x["attributes"]) for x in d.get("data",[])])

    s,d=asc("GET",f"/v1/apps/{APP}/subscriptionGroups?limit=5")
    for g in d["data"]:
        s2,d2=asc("GET",f"/v1/subscriptionGroups/{g['id']}/versions?limit=5")
        for ver in d2.get("data",[]): items.append(("subscriptionGroupVersion","subscriptionGroupVersions",ver["id"]))
        s2,d2=asc("GET",f"/v1/subscriptionGroups/{g['id']}/subscriptions?limit=50")
        for x in d2["data"]:
            print("SUB",x["id"],x["attributes"])
            s3,d3=asc("GET",f"/v1/subscriptions/{x['id']}/versions?limit=5")
            for ver in d3.get("data",[]): print(" SUBVER",ver["id"],ver["attributes"])
            s3,d3=asc("GET",f"/v1/subscriptions/{x['id']}/subscriptionLocalizations?limit=20")
            print(" SUBLOC",[(l["attributes"].get("locale"),l["attributes"].get("state")) for l in d3.get("data",[])])
            s3,d3=asc("GET",f"/v1/subscriptions/{x['id']}/prices?limit=5&include=subscriptionPricePoint")
            print(" SUBPRICES",s3,len(d3.get("data",[])))
    s,d=asc("GET",f"/v1/apps/{APP}/inAppPurchasesV2?limit=50")
    for x in d["data"]:
        print("IAP",x["id"],x["attributes"])
        s3,d3=asc("GET",f"/v2/inAppPurchases/{x['id']}/versions?limit=5")
        for ver in d3.get("data",[]): print(" IAPVER",ver["id"],ver["attributes"])
    for a in apps: print("RCAPP",a["id"],a.get("type"),sorted(a.keys()))
if MODE=="diag": diag()
elif MODE=="fix_texts": fix_texts()
elif MODE=="apple_images": fix_texts(); apple_images()
elif MODE=="attach": attach_and_notes(); availability()
elif MODE=="submit_apple": submit_apple()
elif MODE=="play_submit": play_submit()
elif MODE=="verify": verify()
