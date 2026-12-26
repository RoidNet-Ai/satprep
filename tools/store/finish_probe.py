#!/usr/bin/env python3
"""Full read-only store probe for satprep: ASC + Play + RevenueCat."""
import json, os, time, urllib.request, urllib.error
PKG="com.roidnet.satprep"; APP="6848824515"
import jwt
now=int(time.time())
tok=jwt.encode({"iss":os.environ["ASC_ISSUER_ID"],"iat":now,"exp":now+1200,"aud":"appstoreconnect-v1"},
  os.environ["ASC_KEY_P8"],algorithm="ES256",headers={"kid":os.environ["ASC_KEY_ID"],"typ":"JWT"})
def asc(path):
    r=urllib.request.Request("https://api.appstoreconnect.apple.com"+path,headers={"Authorization":f"Bearer {tok}"})
    try:
        with urllib.request.urlopen(r,timeout=60) as x: return x.status,json.loads(x.read())
    except urllib.error.HTTPError as e:
        return e.code,{"err":e.read().decode()[:500]}
def show(label,path,fields=None):
    s,d=asc(path); print(f"\nASC {label} {s}")
    items=d.get("data",[]) if isinstance(d,dict) else []
    if isinstance(items,dict): items=[items]
    for it in items:
        a=it.get("attributes",{})
        print(" ",it["id"],{k:a.get(k) for k in fields} if fields else a)
    if s>=400: print(" ",d)
    return d
show("app",f"/v1/apps/{APP}",["name","bundleId","primaryLocale","sku"])
vers=show("versions",f"/v1/apps/{APP}/appStoreVersions?limit=10",
  ["versionString","appStoreState","releaseType","copyright","createdDate"])
for v in vers.get("data",[]):
    vid=v["id"]
    show(f"v{v['attributes'].get('versionString')} build",f"/v1/appStoreVersions/{vid}/build",["version","processingState","uploadedDate","expired"])
    locs=show(" localizations",f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=50",["locale","description"])
    for l in locs.get("data",[]):
        desc=l["attributes"].get("description") or ""
        print("   desc",l["attributes"]["locale"],"len",len(desc),"terms","Terms" in desc,"privacy","Privacy" in desc)
        s,d=asc(f"/v1/appStoreVersionLocalizations/{l['id']}/appScreenshotSets?limit=20")
        for st in d.get("data",[]):
            s2,d2=asc(f"/v1/appScreenshotSets/{st['id']}/appScreenshots?limit=20")
            shots=d2.get("data",[])
            print("   shots",l["attributes"]["locale"],st["attributes"].get("screenshotDisplayType"),len(shots),
                  [x["attributes"].get("assetDeliveryState",{}).get("state") for x in shots][:3])
    show(" reviewDetail",f"/v1/appStoreVersions/{vid}/appStoreReviewDetail",["contactFirstName","contactEmail","contactPhone","demoAccountRequired","notes"])
    # notes length only
    s,d=asc(f"/v1/appStoreVersions/{vid}/appStoreReviewDetail")
    if d.get("data"): print("   notes_len",len(d["data"]["attributes"].get("notes") or ""))
show("builds",f"/v1/builds?filter[app]={APP}&limit=10&sort=-uploadedDate",["version","processingState","uploadedDate","expired"])
show("appInfos",f"/v1/apps/{APP}/appInfos?limit=5",["appStoreState","state"])
s,d=asc(f"/v1/apps/{APP}/appInfos?limit=5")
for ai in d.get("data",[]):
    show(" infoLocalizations",f"/v1/appInfos/{ai['id']}/appInfoLocalizations?limit=50",["locale","name","subtitle","privacyPolicyUrl"])
show("availability",f"/v1/apps/{APP}/appAvailabilityV2",[])
s,d=asc(f"/v1/apps/{APP}/appAvailabilityV2?include=territoryAvailabilities&limit[territoryAvailabilities]=200")
inc=d.get("included",[]); print(" territories",len(inc),
  "available",sum(1 for x in inc if x["attributes"].get("available")))
show("iap",f"/v1/apps/{APP}/inAppPurchasesV2?limit=50",["productId","name","state","inAppPurchaseType"])
show("subGroups",f"/v1/apps/{APP}/subscriptionGroups?limit=10",["referenceName"])
s,d=asc(f"/v1/apps/{APP}/subscriptionGroups?limit=10")
for g in d.get("data",[]):
    show(" subs",f"/v1/subscriptionGroups/{g['id']}/subscriptions?limit=50",["productId","name","state","subscriptionPeriod"])
show("reviewSubmissions",f"/v1/apps/{APP}/reviewSubmissions?limit=10",["state","platform","submittedDate"])
# Play
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
info=json.loads(os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"])
creds=service_account.Credentials.from_service_account_info(info,scopes=["https://www.googleapis.com/auth/androidpublisher"])
ps=AuthorizedSession(creds); base=f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}"
r=ps.post(base+"/edits",json={}); eid=r.json()["id"]; print("\nPLAY edit",r.status_code)
for kind in ("listings","tracks","details"):
    r=ps.get(f"{base}/edits/{eid}/{kind}"); print("PLAY",kind,r.status_code,json.dumps(r.json())[:1500])
for loc in ("en-US","ar","es-US","es-419","es-ES"):
    r=ps.get(f"{base}/edits/{eid}/listings/{loc}")
    print("PLAY listing",loc,r.status_code,(r.json().get("title") if r.ok else ""))
    for img in ("phoneScreenshots","sevenInchScreenshots","tenInchScreenshots","featureGraphic","icon"):
        r=ps.get(f"{base}/edits/{eid}/listings/{loc}/{img}")
        print("  ",img,r.status_code,len(r.json().get("images",[])) if r.ok else r.text[:120])
ps.delete(f"{base}/edits/{eid}")
for kind in ("subscriptions","oneTimeProducts"):
    r=ps.get(f"{base}/{kind}"); print("PLAY",kind,r.status_code)
    for i in r.json().get(kind,[]):
        print("  ",i.get("productId"),json.dumps(i)[:600])
# RevenueCat
def rc(path):
    r=urllib.request.Request("https://api.revenuecat.com"+path,headers={"Authorization":"Bearer "+os.environ["REVENUECAT_DEV_KEY"]})
    try:
        with urllib.request.urlopen(r,timeout=60) as x: return x.status,json.loads(x.read())
    except urllib.error.HTTPError as e: return e.code,{"err":e.read().decode()[:300]}
s,d=rc("/v2/projects/proj343b7443/apps?limit=20"); print("\nRC apps",s)
for a in d.get("items",[]): print("  ",a["id"],a.get("name"),a.get("type"),a.get("bundle_id") or a.get("package_name"))
s,d=rc("/v2/projects/proj343b7443/products?limit=100"); print("RC products",s,len(d.get("items",[])))
for p in d.get("items",[]): print("  ",p.get("store_identifier"),p.get("type"),p.get("app_id"))
s,d=rc("/v2/projects/proj343b7443/entitlements?limit=20"); print("RC entitlements",s,[(e["id"],e.get("lookup_key")) for e in d.get("items",[])])
s,d=rc("/v2/projects/proj343b7443/offerings?limit=20"); print("RC offerings",s,[(o["id"],o.get("lookup_key"),o.get("is_current")) for o in d.get("items",[])])
