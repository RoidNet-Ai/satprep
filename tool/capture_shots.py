#!/usr/bin/env python3
"""Real-emulator store captures: Pro-seeded debug build, 3 locales, phone+tablet."""
import os, re, subprocess, sys, time, xml.etree.ElementTree as ET
PKG="com.roidnet.satprep"; OUT="raw-shots"
L={"en":dict(start="Start",map="Map",vocab="Vocab",module="Module",plan="Plan",review="Review mistakes",startmod="Start module"),
   "ar":dict(start="ابدأ",map="الخريطة",vocab="مفردات",module="وحدة",plan="خطة",review="مراجعة الأخطاء",startmod="ابدأ الوحدة"),
   "es":dict(start="Empezar",map="Mapa",vocab="Vocabulario",module="Módulo",plan="Plan",review="Repasar errores",startmod="Iniciar módulo")}
def sh(*a,check=False):
    r=subprocess.run(a,capture_output=True,text=True)
    if check and r.returncode: print("FAIL",a,r.stdout[-500:],r.stderr[-500:])
    return r
def adb(*a): return sh("adb",*a)
def tap(x,y): adb("shell","input","tap",str(int(x)),str(int(y))); time.sleep(1.6)
def swipe(x1,y1,x2,y2,ms=450): adb("shell","input","swipe",str(int(x1)),str(int(y1)),str(int(x2)),str(int(y2)),str(ms)); time.sleep(1.2)
def dump():
    adb("shell","uiautomator","dump","/sdcard/ui.xml")
    r=adb("shell","cat","/sdcard/ui.xml")
    try: return ET.fromstring(r.stdout)
    except Exception: return None
def find(text,idx=0):
    root=dump()
    if root is None: return None
    hits=[]
    for n in root.iter("node"):
        if n.get("text")==text:
            m=re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]",n.get("bounds",""))
            if m: hits.append(tuple(map(int,m.groups())))
    hits.sort(key=lambda b:b[1])
    return hits[idx] if len(hits)>idx else None
def tap_text(text,idx=0,label=""):
    b=find(text,idx)
    if not b: print("NOT FOUND",label or text,idx); return False
    tap((b[0]+b[2])//2,(b[1]+b[3])//2); print("tapped",label or text,b); return True
def shot(path):
    os.makedirs(os.path.dirname(path),exist_ok=True)
    r=subprocess.run(["adb","exec-out","screencap","-p"],capture_output=True)
    open(path,"wb").write(r.stdout); print("shot",path,len(r.stdout))
def seed(locale):
    test_date=int((time.time()+42*86400)*1000)
    wrong="".join(f"<string>rwR00{i}</string>" for i in range(1,7))
    known="".join(f"<string>{w}</string>" for w in ["abate","abdicate","aberration","abstain","accolade","accommodate","accord","accountable","accumulate","accurate","achieve","acknowledge","acquire","adapt","adequate","adjacent","adjust","admire","admit","advance","advantage","adventure","advise","advocate","affect"])
    acc="".join(f"<string>{s}|1</string>" for s in ["reading","writing","algebra","data","geometry","advanced"]*4)
    xml=f"""<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map>
<boolean name="flutter.is_premium" value="true" />
<boolean name="flutter.onboarding_done_v2" value="true" />
<string name="flutter.app_locale">{locale}</string>
<long name="flutter.sat_test_date" value="{test_date}" />
<set name="flutter.sat_wrong">{wrong}</set>
<set name="flutter.sat_known">{known}</set>
<set name="flutter.sat_acc">{acc}</set>
</map>"""
    import base64
    adb("shell","am","force-stop",PKG)
    adb("shell","pm","clear",PKG)
    b64=base64.b64encode(xml.encode()).decode()
    r=adb("shell",f"run-as {PKG} sh -c 'mkdir -p shared_prefs && echo {b64} | base64 -d > shared_prefs/FlutterSharedPreferences.xml && cat shared_prefs/FlutterSharedPreferences.xml'")
    print("seed",locale,"OK" if "is_premium" in r.stdout else r.stdout[-200:]+r.stderr[-200:])
    launch()
def launch():
    adb("shell","monkey","-p",PKG,"-c","android.intent.category.LAUNCHER","1")
    time.sleep(7)
def relaunch():
    adb("shell","am","force-stop",PKG); time.sleep(1); launch()
def run(form,W,H):
    for locale in ("en","ar","es"):
        t=L[locale]; base=f"{OUT}/{form}/{locale}"
        seed(locale)
        shot(f"{base}/01_map.png")
        swipe(W//2,H*0.75,W//2,H*0.25)   # stations lower
        shot(f"{base}/02_stations.png")
        swipe(W//2,H*0.25,W//2,H*0.85); swipe(W//2,H*0.25,W//2,H*0.85)
        tap_text(t["start"],0,"start reading")
        shot(f"{base}/03_reading.png")
        # answer first option: tap row of "A" chip
        b=find("A")
        if b: tap(W//2,(b[1]+b[3])//2)
        else: tap(W//2,H*0.62)
        swipe(W//2,H*0.7,W//2,H*0.35)
        shot(f"{base}/05_solution.png")
        relaunch()  # runner has no close; restart returns to map
        # writing: scroll a little, first visible Start after reading card
        swipe(W//2,H*0.75,W//2,H*0.42)
        tap_text(t["start"],0,"start writing-ish")
        shot(f"{base}/04_writing.png")
        relaunch()
        tap_text(t["vocab"],0,"tab vocab")
        shot(f"{base}/06_vocab.png")
        tap(W//2,H*0.45)
        shot(f"{base}/07_vocab_flip.png")
        tap_text(t["plan"],0,"tab plan")
        shot(f"{base}/08_plan.png")
        tap_text(t["map"],0,"tab map")
        # scroll to bottom for review card
        for _ in range(4): swipe(W//2,H*0.8,W//2,H*0.2)
        if tap_text(t["review"],0,"review"):
            shot(f"{base}/09_review.png")
            relaunch()
        else:
            shot(f"{base}/09_review.png")
        tap_text(t["module"],0,"tab module")
        shot(f"{base}/11_module_intro.png")
        tap_text(t["startmod"],0,"start module")
        shot(f"{base}/10_timed.png")
if __name__=="__main__":
    adb("install","-r","build/app/outputs/flutter-apk/app-debug.apk")
    print("phone"); run("phone",1080,2400)
    adb("shell","wm","size","1600x2560"); adb("shell","wm","density","320"); time.sleep(3)
    print("tablet"); run("tablet",1600,2560)
    adb("shell","wm","size","reset"); adb("shell","wm","density","reset")
    print("CAPTURE DONE")
