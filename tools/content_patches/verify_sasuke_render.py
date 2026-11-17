"""Build a disposable native Flash view using the live MonsterSprite renderer."""
import shutil
import subprocess

from fix_sasuke_trial_models import *


def build_view():
    view = ROOT / 'www/sasuke-model-audit'
    view.mkdir(exist_ok=True)
    data = trial.fields(trial.amf.Parser((CANDIDATE/'dat/GameData.dat').read_bytes()).value())
    subset = trial.obj(Mob=trial.obj(**{str(row[0]):trial.fields(data['Mob'])[str(row[0])] for row in trial.PHASES}))
    (view/'mobs.dat').write_bytes(trial.amf.write(subset))
    shutil.copy2(CANDIDATE/f'swf/Mob/{BUNDLE}.swf', view/'models.swf')
    source = AUDIT/'SasukeRenderAudit.as'
    source.write_text('''package {
import flash.display.*;
import flash.events.*;
import flash.net.*;
import flash.system.*;
import flash.text.*;
import flash.utils.*;
[SWF(width="1120",height="730",frameRate="30",backgroundColor="#bec4ce")]
public class SasukeRenderAudit extends Sprite {
 private var info:TextField = new TextField();
 private var sprites:Array = [];
 private var domain:ApplicationDomain = ApplicationDomain.currentDomain;
 private var keep:Array = [];
 private var actionIndex:int = -1;
 private var actions:Array = [1,3,30,31,6,2];
 private var actionNames:Array = ["stand","move","attack1","attack2","hit1","jump"];
 private var start:int;
 public function SasukeRenderAudit() {
  stage.scaleMode = StageScaleMode.NO_SCALE; stage.align = StageAlign.TOP_LEFT;
  info.width=1110; info.height=100; info.defaultTextFormat=new TextFormat("Arial",20,0x152337); addChild(info);
  info.text="Loading live MainLib and one bundle for all three phases...";
  loadSwf("/act_web_nya_208_isolated/asset/MainLib.swf", function():void {
   loadSwf("models.swf", function():void {
    var bytes:URLLoader=new URLLoader(); bytes.dataFormat=URLLoaderDataFormat.BINARY;
    bytes.addEventListener(Event.COMPLETE,function(e:Event):void {
     try {
      var mgr:Class=domain.getDefinition("com.mxw.common.gameCommon.managers.ImgManager") as Class;
      mgr["getInstance"]().data=ByteArray(bytes.data).readObject(); setup();
     } catch(error:Error) {info.text="ERROR: "+error.getStackTrace();}
    }); bytes.load(new URLRequest("mobs.dat"));
   });
  });
 }
 private function loadSwf(url:String,done:Function):void {
  var loader:Loader=new Loader(); keep.push(loader);
  loader.contentLoaderInfo.addEventListener(Event.COMPLETE,function(e:Event):void {done();});
  loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,function(e:Event):void {info.text="ERROR loading "+url;});
  loader.load(new URLRequest(url),new LoaderContext(false,domain));
 }
 private function setup():void {
  var cls:Class=domain.getDefinition("com.mxw.roles.avatar.MonsterSprite") as Class;
  for(var phase:int=0;phase<3;phase++) for(var side:int=0;side<2;side++) {
   var sprite:Object=new cls(); sprite.skin=5200200+phase; sprite.x=190+phase*365; sprite.y=side==0?320:655;
   sprite.direction=side; sprite.setAction(1,true,true); sprite.play();
   sprites.push(sprite); addChild(sprite as DisplayObject);
   var label:TextField=new TextField();label.defaultTextFormat=new TextFormat("Arial",18,0x152337);
   label.text="Phase "+(phase+1)+(side==0?" -> player":" <- player"); label.width=330;
   label.x=phase*365+30;label.y=side==0?110:440;addChild(label);
  }
  start=getTimer();addEventListener(Event.ENTER_FRAME,tick);
 }
 private function tick(e:Event):void {
  try {
   var index:int=int((getTimer()-start)/2500)%actions.length;
   var count:int=0;
   for each(var sprite:Object in sprites) {
    if(index!=actionIndex) {sprite.setAction(actions[index],true,true);sprite.play();}
    sprite.tick(33);sprite.render();
    var bmd:Object=sprite.interactiveSprite.bmd;
    if(bmd && bmd.width>20 && bmd.height>20) count++;
   }
   actionIndex=index;
   info.text="Actual live MonsterSprite | 3 phases x 2 directions | "+actionNames[index]+"\\nVisible native bitmaps: "+count+"/6 | all phase art loaded by one SWF request";
  } catch(error:Error) {info.text="ERROR: "+error.getStackTrace();removeEventListener(Event.ENTER_FRAME,tick);}
 }
}}
''',encoding='utf-8')
    subprocess.run([str(JAVA),'-Dflexlib='+str(SDK/'frameworks'),'-jar',str(SDK/'lib/mxmlc.jar'),
                    '-load-config=','-target-player=11.1','-external-library-path='+str(SDK/'frameworks/libs/player/27.0/playerglobal.swc'),
                    '-output='+str(view/'audit.swf'),str(source)],check=True)
    (view/'index.html').write_text('''<!doctype html><title>Sasuke model rendering check</title>
<body style="margin:0;background:#bec4ce"><object type="application/x-shockwave-flash" data="audit.swf" width="1120" height="730"><param name="movie" value="audit.swf"><param name="allowScriptAccess" value="always"></object></body>''',encoding='utf-8')
    print('Native renderer audit: http://127.0.0.1:19280/sasuke-model-audit/index.html')


if __name__=='__main__':
    build_view()
