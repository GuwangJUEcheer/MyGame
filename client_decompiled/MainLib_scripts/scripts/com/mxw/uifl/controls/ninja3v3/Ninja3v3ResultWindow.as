package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class Ninja3v3ResultWindow extends UIWindow
   {
      
      private var _resultBg:MovieClip;
      
      private var _closeBtn:ProgramButton;
      
      private var _ok:MovieClip;
      
      private var _win:Sprite;
      
      private var _fail:Sprite;
      
      private var _draw:TextField;
      
      private var _leftTeam:MGlowLabel;
      
      private var _rightTeam:MGlowLabel;
      
      private var _personal:MGlowLabel;
      
      private var _modeNotice:MGlowLabel;
      
      private var _data:Object;
      
      private var _uiReady:Boolean;
      
      public function Ninja3v3ResultWindow()
      {
         super(750,400,false);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         background.visible = false;
         titleTextField.visible = false;
         closeBtn.visible = false;
         var loader:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_JueDou_btnBg",true);
         if(loader.content)
         {
            createResultUI();
         }
         else
         {
            loader.mcIgnoreLoading.addEventListener(Event.COMPLETE,onAssetsLoaded,false,0,true);
         }
      }
      
      private function onAssetsLoaded(param1:Event) : void
      {
         if(param1 && param1.target)
         {
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,onAssetsLoaded);
         }
         createResultUI();
      }
      
      private function createResultUI() : void
      {
         if(_uiReady)
         {
            return;
         }
         _uiReady = true;
         var bgClass:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_resultBg") as Class;
         _resultBg = new bgClass() as MovieClip;
         _resultBg.width = 750;
         addChild(_resultBg);
         setSize(750,_resultBg.height);
         var failClass:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_ShiBai") as Class;
         _fail = new failClass() as Sprite;
         _fail.x = (width - _fail.width) / 2;
         _fail.y = 4 * UIConfig.BORDER_GAP - 25;
         addChild(_fail);
         var winClass:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_ShengLi") as Class;
         _win = new winClass() as Sprite;
         _win.x = (width - _win.width) / 2;
         _win.y = 4 * UIConfig.BORDER_GAP - 25;
         addChild(_win);
         _draw = new TextField();
         _draw.x = 0;
         _draw.y = 4 * UIConfig.BORDER_GAP + 5;
         _draw.width = width;
         _draw.height = 70;
         _draw.mouseEnabled = false;
         _draw.selectable = false;
         var drawFormat:TextFormat = new TextFormat("_sans",38,16763904,true);
         drawFormat.align = "center";
         _draw.defaultTextFormat = drawFormat;
         _draw.filters = [new GlowFilter(0,1,5,5,5)];
         _draw.text = "平 局";
         addChild(_draw);
         _closeBtn = new ProgramButton();
         _closeBtn.style = {"upSkin":"UISwf_JueDou_btnBg"};
         addChild(_closeBtn);
         _closeBtn.x = (width - _closeBtn.width) / 2;
         _closeBtn.y = height - _closeBtn.height - 20;
         _closeBtn.addEventListener(MouseEvent.CLICK,onReturn,false,0,true);
         var okClass:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_ok") as Class;
         _ok = new okClass() as MovieClip;
         _ok.x = (_closeBtn.width - _ok.width) / 2;
         _ok.y = (_closeBtn.height - _ok.height) / 2;
         _closeBtn.addChild(_ok);
         _leftTeam = glowLabel(250,20,width / 2 - 270,_closeBtn.y - 82,"center");
         _rightTeam = glowLabel(250,20,width / 2 + 20,_closeBtn.y - 82,"center");
         _personal = glowLabel(560,22,(width - 560) / 2,_closeBtn.y - 50,"center");
         _modeNotice = glowLabel(620,20,(width - 620) / 2,_closeBtn.y - 27,"center");
         addChild(_leftTeam);
         addChild(_rightTeam);
         addChild(_personal);
         addChild(_modeNotice);
         if(_data)
         {
            updateView();
         }
      }
      
      public function setData(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         _data = param1;
         if(!_uiReady)
         {
            return;
         }
         updateView();
      }
      
      private function updateView() : void
      {
         var isDraw:Boolean = int(_data.winner) == 0;
         var isWin:Boolean = !isDraw && int(_data.winner) == int(_data.team);
         _win.visible = isWin;
         _fail.visible = !isDraw && !isWin;
         _draw.visible = isDraw;
         var yellowName:String = _data.yellowTeamName ? escapeHtml(String(_data.yellowTeamName)) : "战队一";
         var blueName:String = _data.blueTeamName ? escapeHtml(String(_data.blueTeamName)) : "战队二";
         _leftTeam.htmlText = "<font color=\'#ffd15c\'>" + yellowName + "：</font><font color=\'#00ff00\'>" + _data.yellowScore + "</font>";
         _rightTeam.htmlText = "<font color=\'#63b8ff\'>" + blueName + "：</font><font color=\'#00ff00\'>" + _data.blueScore + "</font>";
         _personal.htmlText = "<font color=\'#ffcc66\'>个人表现：</font><font color=\'#00ff00\'>击杀 " + _data.kills + "　阵亡 " + _data.deaths + "　据点 " + _data.flags + "</font>";
         _modeNotice.htmlText = int(_data.mode) == 2 ? "<font color=\'#ffb347\'>挑战切磋：本场不累计赛季积分、胜场、场次和奖励</font>" : (int(_data.mode) == 3 ? "<font color=\'#ffd15c\'>晋级赛：胜者将进入下一轮，本场不累计预选积分</font>" : (int(_data.mode) == 4 ? "<font color=\'#ff8a65\'>预选赛已锁榜：本场不累计积分、胜场、场次和奖励</font>" : "<font color=\'#66ff99\'>匹配赛：本场结果已计入赛季数据</font>"));
      }
      
      private function glowLabel(param1:Number, param2:Number, param3:Number, param4:Number, param5:String) : MGlowLabel
      {
         var result:MGlowLabel = new MGlowLabel();
         result.adjustContent = false;
         result.enableScrollText = false;
         result.setSize(param1,param2);
         result.setPosition(param3,param4);
         result.align = param5;
         return result;
      }
      
      private function escapeHtml(param1:String) : String
      {
         return param1.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");
      }
      
      private function onReturn(param1:MouseEvent) : void
      {
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_RESULT_WINDOW,false);
      }
   }
}

