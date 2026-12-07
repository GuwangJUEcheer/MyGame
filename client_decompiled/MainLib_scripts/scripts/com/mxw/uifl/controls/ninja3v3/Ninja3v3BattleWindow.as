package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.controls.muyedazhan.MGlowBtn;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class Ninja3v3BattleWindow extends MWindow
   {
      
      private var _teamBtn:MGlowBtn;
      
      private var _playerBtn:MGlowBtn;
      
      private var _rightArrowBtn:Sprite;
      
      private var _leftArrowBtn:Sprite;
      
      private var _titleBg:Sprite;
      
      private var _infoBg:Sprite;
      
      private var _titleTfArr:Array;
      
      private var _list:List;
      
      private var _selfInfo:MGlowLabel;
      
      private var _time:MGlowLabel;
      
      private var _isTeamRank:Boolean = true;
      
      private var _data:Object;
      
      private const TEAM_TITLES:Array = ["排名","战队名","积分"];
      
      private const PLAYER_TITLES:Array = ["排名","角色名","击杀"];
      
      public function Ninja3v3BattleWindow()
      {
         super();
         isRespondESCKey = false;
         createUI();
      }
      
      private function createUI() : void
      {
         var position:Point = null;
         _titleBg = new TrackerTitleSKin();
         addChild(_titleBg);
         _leftArrowBtn = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdLeftArrow",true).mcIgnoreLoading;
         addChild(_leftArrowBtn);
         _rightArrowBtn = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdRightArrow",true).mcIgnoreLoading;
         addChild(_rightArrowBtn);
         _leftArrowBtn.x = _rightArrowBtn.x = _titleBg.width - 20;
         _leftArrowBtn.y = _rightArrowBtn.y = 2;
         _leftArrowBtn.name = "leftarrow";
         _rightArrowBtn.name = "rightarrow";
         _leftArrowBtn.useHandCursor = _leftArrowBtn.buttonMode = true;
         _rightArrowBtn.useHandCursor = _rightArrowBtn.buttonMode = true;
         _leftArrowBtn.mouseEnabled = _rightArrowBtn.mouseEnabled = true;
         _leftArrowBtn.visible = false;
         _rightArrowBtn.addEventListener(MouseEvent.CLICK,onArrowHandler,false,0,true);
         _leftArrowBtn.addEventListener(MouseEvent.CLICK,onArrowHandler,false,0,true);
         _infoBg = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdBg",true).mcIgnoreLoading;
         _infoBg.mouseEnabled = false;
         _infoBg.y = _titleBg.y + _titleBg.height - 6;
         addChild(_infoBg);
         _titleTfArr = [];
         var columnWidth:int = 35;
         position = new Point();
         position.x = 5;
         position.y = _titleBg.y + _titleBg.height;
         createListLabel(TEAM_TITLES[0],position,columnWidth);
         position.x += columnWidth;
         columnWidth = 90;
         createListLabel(TEAM_TITLES[1],position,columnWidth);
         position.x += columnWidth;
         columnWidth = 35;
         createListLabel(TEAM_TITLES[2],position,columnWidth,false);
         var line:Sprite = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdhLine",true).mcIgnoreLoading;
         line.width = _titleBg.width;
         line.y = position.y + 18;
         addChild(line);
         _teamBtn = new MGlowBtn();
         _teamBtn.setLabel = "战队排行";
         _teamBtn.x = 5;
         _teamBtn.y = 2;
         _teamBtn.name = "team";
         addChild(_teamBtn);
         _teamBtn.addEventListener(MGlowBtn.SELECTED_BUTTON,onTabClickHandler,false,0,true);
         _playerBtn = new MGlowBtn();
         _playerBtn.setLabel = "个人排行";
         _playerBtn.x = _teamBtn.x + _teamBtn.width + 10;
         _playerBtn.y = 2;
         _playerBtn.name = "player";
         addChild(_playerBtn);
         _playerBtn.addEventListener(MGlowBtn.SELECTED_BUTTON,onTabClickHandler,false,0,true);
         _teamBtn.useHandCursor = _teamBtn.buttonMode = true;
         _playerBtn.useHandCursor = _playerBtn.buttonMode = true;
         _teamBtn.mouseEnabled = _playerBtn.mouseEnabled = true;
         _list = new List();
         _list.width = _titleBg.width - 5;
         _list.height = 200;
         _list.rowHeight = 20;
         _list.setStyle("cellRenderer",Ninja3v3BattleInfoCell);
         _list.move(0,position.y + 18);
         addChild(_list);
         var bottomLine:Sprite = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdhLine",true).mcIgnoreLoading;
         bottomLine.width = _titleBg.width;
         bottomLine.y = _list.y + _list.height;
         addChild(bottomLine);
         _selfInfo = new MGlowLabel();
         _selfInfo.width = _titleBg.width - 10;
         _selfInfo.height = 25;
         _selfInfo.setPosition(UIConfig.BORDER_GAP,_list.y + _list.height + 3);
         _selfInfo.htmlText = "";
         addChild(_selfInfo);
         _time = new MGlowLabel();
         _time.adjustContent = false;
         _time.align = "center";
         _time.color = UIConfig.UI_YELLOW;
         _time.bold = true;
         _time.setSize(_titleBg.width,22);
         _time.setPosition(0,_selfInfo.y + 20);
         _time.text = "剩余 00:00";
         addChild(_time);
         _teamBtn.defaultSelect = true;
      }
      
      override public function resize() : void
      {
         x = Config.STAGE_WIDTH - width;
         y = API.ui.content.questTrackerWindow ? API.ui.content.questTrackerWindow.y : 0;
      }
      
      public function setData(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         _data = param1;
         updateView();
      }
      
      private function updateView() : void
      {
         var source:Array = _isTeamRank ? createTeamRows() : createPlayerRows();
         _list.dataProvider = new DataProvider(source);
         updateTitle();
         updateSelfInfo();
         var remain:int = int(_data.remain);
         _time.text = "剩余 " + two(remain / 60) + ":" + two(remain % 60);
      }
      
      private function createTeamRows() : Array
      {
         var rows:Array = [{
            "rank":0,
            "name":(_data.yellowTeamName ? String(_data.yellowTeamName) : "战队一"),
            "score":int(_data.yellowScore),
            "color":UIConfig.UI_YELLOW
         },{
            "rank":0,
            "name":(_data.blueTeamName ? String(_data.blueTeamName) : "战队二"),
            "score":int(_data.blueScore),
            "color":UIConfig.UI_BLUE
         }];
         rows.sort(sortScore);
         var i:int = 0;
         while(i < rows.length)
         {
            rows[i].rank = i + 1;
            i++;
         }
         return rows;
      }
      
      private function createPlayerRows() : Array
      {
         var rows:Array = [];
         var players:Array = _data.players ? _data.players as Array : [];
         var i:int = 0;
         while(i < players.length)
         {
            var player:Object = players[i];
            rows.push({
               "rank":0,
               "name":String(player.name),
               "score":int(player.kills),
               "flags":int(player.flags),
               "deaths":int(player.deaths),
               "color":(int(player.team) == 1 ? UIConfig.UI_YELLOW : UIConfig.UI_BLUE)
            });
            i++;
         }
         rows.sort(sortPlayer);
         i = 0;
         while(i < rows.length)
         {
            rows[i].rank = i + 1;
            i++;
         }
         return rows;
      }
      
      private function sortScore(param1:Object, param2:Object) : Number
      {
         if(int(param1.score) != int(param2.score))
         {
            return int(param2.score) - int(param1.score);
         }
         return String(param1.name) > String(param2.name) ? 1 : -1;
      }
      
      private function sortPlayer(param1:Object, param2:Object) : Number
      {
         if(int(param1.score) != int(param2.score))
         {
            return int(param2.score) - int(param1.score);
         }
         if(int(param1.flags) != int(param2.flags))
         {
            return int(param2.flags) - int(param1.flags);
         }
         if(int(param1.deaths) != int(param2.deaths))
         {
            return int(param1.deaths) - int(param2.deaths);
         }
         return String(param1.name) > String(param2.name) ? 1 : -1;
      }
      
      private function updateSelfInfo() : void
      {
         var kills:int = 0;
         var deaths:int = 0;
         var flags:int = 0;
         var selfId:int = API.dataCenter.stats ? int(API.dataCenter.stats.id) : 0;
         var players:Array = _data.players ? _data.players as Array : [];
         var i:int = 0;
         while(i < players.length)
         {
            if(int(players[i].charId) == selfId)
            {
               kills = int(players[i].kills);
               deaths = int(players[i].deaths);
               flags = int(players[i].flags);
               break;
            }
            i++;
         }
         _selfInfo.htmlText = "<font color=\'#00ff00\'>个人战绩：" + kills + "/" + deaths + "　占点：" + flags + "</font>";
      }
      
      private function updateTitle() : void
      {
         var titles:Array = _isTeamRank ? TEAM_TITLES : PLAYER_TITLES;
         var i:uint = 0;
         while(i < _titleTfArr.length)
         {
            MGlowLabel(_titleTfArr[i]).text = titles[i];
            i++;
         }
      }
      
      private function createListLabel(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var separator:DisplayObject = null;
         var result:MGlowLabel = new MGlowLabel();
         result.adjustContent = false;
         result.color = UIConfig.UI_ZHONG_SE;
         result.align = "center";
         result.setPosition(param2.x,param2.y);
         result.setSize(param3,20);
         result.text = param1;
         addChild(result);
         if(param4)
         {
            separator = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdvLine",true).mcIgnoreLoading;
            separator.x = param2.x + param3;
            separator.y = param2.y + 2;
            addChild(separator);
         }
         _titleTfArr.push(result);
      }
      
      private function onTabClickHandler(param1:Event) : void
      {
         if(param1.target.name == "team")
         {
            _playerBtn.resetStat();
            _isTeamRank = true;
         }
         else
         {
            _teamBtn.resetStat();
            _isTeamRank = false;
         }
         if(_data)
         {
            updateView();
         }
         else
         {
            updateTitle();
         }
      }
      
      private function onArrowHandler(param1:MouseEvent) : void
      {
         showView(param1.currentTarget.name == "leftarrow");
      }
      
      private function showView(param1:Boolean) : void
      {
         var child:DisplayObject = null;
         var i:int = 0;
         while(i < numChildren)
         {
            child = getChildAt(i);
            child.visible = param1;
            i++;
         }
         _leftArrowBtn.visible = !param1;
      }
      
      private function two(param1:int) : String
      {
         return param1 < 10 ? "0" + param1 : String(param1);
      }
   }
}

