package com.mxw.uifl.controls.worldBoss
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.ImgManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.ByteArray;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class WorldBossWindow extends MWindow
   {
      
      public static var DEBUG_NET_MARK:String = "NONE";
      
      public static var DEBUG_HANDLER_MARK:String = "NONE";
      
      public static var DEBUG_UI_MARK:String = "NONE";
      
      private static const BUTTON_TEXT_COLOR:uint = 16577692;
      
      private static const TOP_NAME_COLOR_1:uint = 16724787;
      
      private static const TOP_NAME_COLOR_2:uint = 65382;
      
      private static const TOP_NAME_COLOR_3:uint = 8031487;
      
      private var _bossDescTf:TextField;
      
      private var _bossNameTf:TextField;
      
      private var _bossPreviewHolder:Sprite;
      
      private var _bossStateTf:TextField;
      
      private var _countdownTf:TextField;
      
      private var _countdownLabelTf:TextField;
      
      private var _nextRefreshTf:TextField;
      
      private var _countdownTimer:Timer;
      
      private var _panelRefreshTimer:Timer;
      
      private var _panelRequestPending:Boolean = false;
      
      private var _damageRewardCache:Array;
      
      private var _killRewardCache:String = "";
      
      private var _myDamageTf:TextField;
      
      private var _myRankTf:TextField;
      
      private var _debugTf:TextField;
      
      private var _rankRows:Array;
      
      private var _remainSeconds:int = 0;
      
      private var _damageRewardRows:Array;
      
      private var _killRewardRow:Object;
      
      private var _worshipCostTf:TextField;
      
      private var _previewDisplay:DisplayObject;
      
      private var _gotoBossBtn:MButton3;
      
      private var _refreshRankBtn:MButton3;
      
      private var _zeroRefreshSent:Boolean = false;
      
      private var _currentBossMapId:int = 0;
      
      private var _buttonCooldownUntil:int = 0;
      
      public function WorldBossWindow()
      {
         super();
         this._rankRows = [];
         this._damageRewardRows = [];
         this._damageRewardCache = [];
         this.createUI();
         title = "火影世界 - 世界Boss";
         this._bossNameTf.text = "世界BOSS";
         if(this._debugTf)
         {
            this._debugTf.textColor = 16711680;
            this._debugTf.borderColor = 16711680;
            this._debugTf.backgroundColor = 16777164;
            this._debugTf.text = "DBG INIT 0424";
            this._debugTf.visible = false;
         }
         this._bossDescTf = null;
         this.setBossState("当前状态：未开启",false);
         this._countdownTf.text = "00:00:00";
         this.setRankings([]);
         this.setMyInfo(null,null,null);
         this.setBaseData();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage,false,0,true);
      }
      
      private function getLocalWorldBossConfig() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"WorldBoss");
         if(_loc1_)
         {
            return _loc1_;
         }
         return this.decodeDatNode(ImgManager.getInstance().data["WorldBoss"]);
      }
      
      private function decodeDatNode(param1:*) : Object
      {
         var _loc2_:ByteArray = null;
         if(param1 == null)
         {
            return null;
         }
         if(param1 is ByteArray)
         {
            _loc2_ = param1 as ByteArray;
            try
            {
               _loc2_.uncompress();
            }
            catch(error:Error)
            {
            }
            _loc2_.position = 0;
            return _loc2_.readObject();
         }
         return param1 as Object;
      }
      
      private function setBaseData() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         try
         {
            _loc1_ = this.getLocalWorldBossConfig();
         }
         catch(error:Error)
         {
            return;
         }
         if(!_loc1_)
         {
            return;
         }
         try
         {
            _loc2_ = this.getLocalMainBossConfig(_loc1_);
         }
         catch(error:Error)
         {
            return;
         }
         if(!_loc2_)
         {
            return;
         }
         try
         {
            this.applyLocalConfigFallback();
            return;
         }
         catch(error:Error)
         {
         }
      }
      
      private function getLocalMainBossConfig(param1:Object) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:* = null;
         if(!param1)
         {
            return null;
         }
         _loc3_ = param1["bosses"];
         _loc2_ = this.decodeDatNode(_loc3_);
         if(!_loc2_)
         {
            return null;
         }
         _loc3_ = _loc2_["main"];
         if(_loc3_)
         {
            return this.decodeDatNode(_loc3_);
         }
         if(_loc2_["mobId"] != null || _loc2_["mapId"] != null || _loc2_["name"] != null)
         {
            return _loc2_;
         }
         return null;
      }
      
      private function normalizeCollection(param1:*) : Array
      {
         var _loc2_:Array = null;
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         param1 = this.decodeDatNode(param1);
         if(param1 == null)
         {
            return null;
         }
         if(param1 is Array)
         {
            return param1 as Array;
         }
         if(param1 is Object)
         {
            _loc2_ = [];
            for(_loc3_ in param1)
            {
               _loc2_.push({
                  "key":_loc3_,
                  "value":this.decodeDatNode(param1[_loc3_])
               });
            }
            _loc2_.sortOn("key",Array.NUMERIC);
            _loc4_ = [];
            for each(_loc5_ in _loc2_)
            {
               _loc4_.push(_loc5_.value);
            }
            return _loc4_;
         }
         return null;
      }
      
      private function normalizeRewardItems(param1:Object) : Array
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc2_ = this.normalizeCollection(param1 ? param1.items : null);
         if(_loc2_ && _loc2_.length > 0)
         {
            return _loc2_;
         }
         _loc3_ = param1 && param1.hasOwnProperty("itemId") ? int(param1.itemId) : (param1 && param1.hasOwnProperty("id") ? int(param1.id) : 0);
         _loc4_ = param1 && param1.hasOwnProperty("count") ? int(param1.count) : 1;
         return _loc3_ > 0 ? [{
            "itemId":_loc3_,
            "count":_loc4_
         }] : null;
      }
      
      private function normalizeKillRewardConfig(param1:Array) : Object
      {
         var _loc2_:Array = [];
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         for each(_loc3_ in param1)
         {
            _loc4_ = this.normalizeRewardItems(_loc3_);
            if(_loc4_ && _loc4_.length > 0)
            {
               _loc2_ = _loc2_.concat(_loc4_);
            }
         }
         return {"items":_loc2_};
      }
      
      private function formatRewardNumber(param1:*) : String
      {
         var _loc2_:String = int(param1);
         var _loc3_:String = "";
         while(_loc2_.length > 3)
         {
            _loc3_ = "," + _loc2_.substr(_loc2_.length - 3) + _loc3_;
            _loc2_ = _loc2_.substring(0,_loc2_.length - 3);
         }
         return _loc2_ + _loc3_;
      }
      
      private function getLocalRefreshTimes(param1:Object) : Array
      {
         var _loc2_:Array = this.normalizeCollection(param1 ? param1["refreshTimes"] : null);
         var _loc3_:Array = [];
         var _loc4_:Object = null;
         var _loc5_:String = null;
         if(!_loc2_)
         {
            return null;
         }
         for each(_loc4_ in _loc2_)
         {
            if(_loc4_ is String)
            {
               _loc5_ = _loc4_;
            }
            else if(_loc4_ && _loc4_.hasOwnProperty("time"))
            {
               _loc5_ = _loc4_.time;
            }
            else
            {
               _loc5_ = null;
            }
            if(Boolean(_loc5_) && _loc5_ != "")
            {
               _loc3_.push(_loc5_.split("-").join(":"));
            }
         }
         return _loc3_;
      }
      
      public function applyLocalConfigFallback() : String
      {
         var _loc1_:Object = this.getLocalWorldBossConfig();
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         if(!_loc1_)
         {
            return "CFG_NULL";
         }
         _loc2_ = this.getLocalMainBossConfig(_loc1_);
         if(_loc2_)
         {
            try
            {
               this.setBossInfo({
                  "name":ObjectAccessor.getFromObject(_loc2_,"name"),
                  "mapId":ObjectAccessor.getFromObject(_loc2_,"mapId"),
                  "enabled":int(ObjectAccessor.getFromObject(_loc2_,"enabled")) == 1,
                  "alive":false
               });
            }
            catch(error:Error)
            {
               return "ERR_BOSS";
            }
            _loc3_ = this.getLocalRefreshTimes(_loc2_);
            if(_loc3_ && _loc3_.length > 0)
            {
               try
               {
                  this.setRemainTime(this.getRemainSecondsFromRefreshTimes(_loc3_));
               }
               catch(error:Error)
               {
                  return "ERR_TIME";
               }
            }
         }
         _loc4_ = this.normalizeCollection(ObjectAccessor.getFromObject(_loc1_,"damageRewards"));
         if(_loc4_)
         {
            try
            {
               this.setDamageRewards(_loc4_);
            }
            catch(error:Error)
            {
               return "ERR_DR";
            }
         }
         _loc5_ = this.normalizeCollection(ObjectAccessor.getFromObject(_loc1_,"killRewards"));
         if(_loc5_)
         {
            try
            {
               this.setKillReward(this.normalizeKillRewardConfig(_loc5_));
            }
            catch(error:Error)
            {
               return "ERR_KR";
            }
         }
         try
         {
            this.setMyInfo(null,null,ObjectAccessor.getFromObject(_loc1_,"worshipCost"));
         }
         catch(error:Error)
         {
            return "ERR_INFO";
         }
         return null;
      }
      
      private function getRemainSecondsFromRefreshTimes(param1:Array) : int
      {
         var _loc2_:Date = new Date();
         var _loc3_:int = _loc2_.getHours() * 3600 + _loc2_.getMinutes() * 60 + _loc2_.getSeconds();
         var _loc4_:Array = [];
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         for each(_loc5_ in param1)
         {
            _loc6_ = _loc5_.split(":");
            if(_loc6_.length >= 2)
            {
               _loc7_ = int(_loc6_[0]);
               _loc8_ = int(_loc6_[1]);
               _loc9_ = _loc6_.length > 2 ? int(_loc6_[2]) : 0;
               _loc10_ = _loc7_ * 3600 + _loc8_ * 60 + _loc9_;
               _loc4_.push(_loc10_);
            }
         }
         _loc4_.sort(Array.NUMERIC);
         for each(_loc10_ in _loc4_)
         {
            if(_loc10_ > _loc3_)
            {
               return _loc10_ - _loc3_;
            }
         }
         return _loc4_.length > 0 ? int(_loc4_[0] + 24 * 3600 - _loc3_) : 0;
      }
      
      private function addDamageRewardLine(param1:Sprite, param2:Number, param3:String) : void
      {
         var _loc4_:Shape = null;
         var _loc5_:TextField = null;
         var _loc6_:Array = [];
         var _loc7_:int = 0;
         var _loc8_:SimpleItemCell = null;
         var _loc9_:MButton3 = null;
         var _loc10_:TextField = null;
         var _loc12_:int = int(this._damageRewardRows.length);
         _loc4_ = new Shape();
         _loc4_.graphics.lineStyle(1,3355443);
         _loc4_.graphics.beginFill(1118481,0.38);
         _loc4_.graphics.drawRect(0,0,294,42);
         _loc4_.graphics.endFill();
         _loc4_.x = 18;
         _loc4_.y = param2;
         param1.addChild(_loc4_);
         _loc5_ = this.createRankTextField(18,param2 + 14,144,18,TextFormatAlign.LEFT);
         _loc5_.text = param3;
         param1.addChild(_loc5_);
         while(_loc7_ < 3)
         {
            _loc8_ = new SimpleItemCell(true,true);
            _loc8_.x = 126 + _loc7_ * 40;
            _loc8_.y = param2 + 5;
            param1.addChild(_loc8_);
            _loc6_.push(_loc8_);
            _loc7_++;
         }
         _loc9_ = this.createSmallButton(258,param2 + 12,50,"领取","damage_reward_" + _loc12_,this.onClickReward);
         _loc9_.name = "damage_reward_" + _loc12_;
         param1.addChild(_loc9_);
         _loc10_ = this.createRankTextField(26,param2 + 21,96,18,TextFormatAlign.LEFT);
         _loc10_.text = "";
         param1.addChild(_loc10_);
         this._damageRewardRows.push({
            "descTf":_loc5_,
            "countTf":_loc10_,
            "btn":_loc9_,
            "cells":_loc6_
         });
      }
      
      private function addKillRewardRow(param1:Sprite, param2:Number) : void
      {
         var _loc3_:Shape = null;
         var _loc4_:TextField = null;
         var _loc5_:Array = [];
         var _loc6_:int = 0;
         var _loc7_:SimpleItemCell = null;
         var _loc8_:MButton3 = null;
         _loc3_ = new Shape();
         _loc3_.graphics.lineStyle(1,3355443);
         _loc3_.graphics.beginFill(1118481,0.38);
         _loc3_.graphics.drawRect(0,0,294,42);
         _loc3_.graphics.endFill();
         _loc3_.x = 18;
         _loc3_.y = param2;
         param1.addChild(_loc3_);
         _loc4_ = this.createRankTextField(18,param2 + 14,144,18,TextFormatAlign.LEFT);
         _loc4_.text = "击杀奖励";
         param1.addChild(_loc4_);
         while(_loc6_ < 4)
         {
            _loc7_ = new SimpleItemCell(true,true);
            _loc7_.x = 86 + _loc6_ * 40;
            _loc7_.y = param2 + 5;
            param1.addChild(_loc7_);
            _loc5_.push(_loc7_);
            _loc6_++;
         }
         _loc8_ = this.createSmallButton(258,param2 + 12,50,"领取","kill_reward",this.onClickReward);
         _loc8_.name = "kill_reward";
         param1.addChild(_loc8_);
         this._killRewardRow = {
            "titleTf":_loc4_,
            "btn":_loc8_,
            "cells":_loc5_
         };
      }
      
      private function addRankRow(param1:Sprite, param2:Number, param3:int) : void
      {
         var _loc4_:Shape = new Shape();
         _loc4_.graphics.beginFill(param3 % 2 == 0 ? 1513239 : 921102,0.35);
         _loc4_.graphics.drawRect(0,0,442,20);
         _loc4_.graphics.endFill();
         _loc4_.x = 16;
         _loc4_.y = param2;
         param1.addChild(_loc4_);
         var _loc5_:TextField = this.createRankTextField(20,param2 + 3,36,16,TextFormatAlign.CENTER);
         var _loc6_:TextField = this.createRankTextField(62,param2 + 3,186,16,TextFormatAlign.CENTER);
         var _loc7_:TextField = this.createRankTextField(250,param2 + 3,62,16,TextFormatAlign.CENTER);
         var _loc8_:TextField = this.createRankTextField(322,param2 + 3,92,16,TextFormatAlign.CENTER);
         var _loc9_:MButton3 = this.createWorshipLink(420,param2 + 1,50,18,param3);
         param1.addChild(_loc5_);
         param1.addChild(_loc6_);
         param1.addChild(_loc7_);
         param1.addChild(_loc8_);
         param1.addChild(_loc9_);
         this._rankRows.push({
            "rankTf":_loc5_,
            "nameTf":_loc6_,
            "levelTf":_loc7_,
            "damageTf":_loc8_,
            "actionBtn":_loc9_
         });
      }
      
      private function createSmallButton(param1:Number, param2:Number, param3:Number, param4:String, param5:String, param6:Function) : MButton3
      {
         var _loc7_:MButton3 = BaseUtil.getButton(param4,param6);
         _loc7_.isScale9Grid = false;
         _loc7_.width = param3;
         _loc7_.x = param1;
         _loc7_.y = param2;
         _loc7_.name = param5;
         return _loc7_;
      }
      
      private function createHeader(param1:Sprite, param2:String, param3:Number) : void
      {
         var _loc4_:Shape = new Shape();
         _loc4_.graphics.lineStyle(2,2236962);
         _loc4_.graphics.beginFill(1644825);
         _loc4_.graphics.drawRect(0,0,param3,32);
         _loc4_.graphics.endFill();
         _loc4_.x = int((param1.width - param3) / 2);
         _loc4_.y = 12;
         param1.addChild(_loc4_);
         var _loc5_:TextField = this.createTextField(_loc4_.x,15,param3,24,13,16773836,true,TextFormatAlign.CENTER);
         _loc5_.text = param2;
         param1.addChild(_loc5_);
      }
      
      private function createPanel(param1:Number, param2:Number, param3:uint = 1315860) : Sprite
      {
         var _loc4_:Sprite = new Sprite();
         _loc4_.graphics.lineStyle(2,2236962);
         _loc4_.graphics.beginFill(param3,0.88);
         _loc4_.graphics.drawRect(0,0,param1,param2);
         _loc4_.graphics.endFill();
         return _loc4_;
      }
      
      private function createSectionTitle(param1:Sprite, param2:String, param3:Number, param4:Number, param5:Number) : void
      {
         var _loc6_:Shape = new Shape();
         _loc6_.graphics.lineStyle(1,3355443);
         _loc6_.graphics.beginFill(2171169);
         _loc6_.graphics.drawRect(0,0,param5,26);
         _loc6_.graphics.endFill();
         _loc6_.x = param3;
         _loc6_.y = param4;
         param1.addChild(_loc6_);
         var _loc7_:TextField = this.createTextField(param3,param4 + 2,param5,24,12,16773836,true,TextFormatAlign.CENTER);
         _loc7_.text = param2;
         param1.addChild(_loc7_);
      }
      
      private function createWorshipLink(param1:Number, param2:Number, param3:Number, param4:Number, param5:int) : MButton3
      {
         return this.createSmallButton(param1,param2,param3,"膜拜","worship_" + param5,this.onClickRankWorship);
      }
      
      private function createRankTextField(param1:Number, param2:Number, param3:Number, param4:Number, param5:String) : TextField
      {
         var _loc6_:TextField = this.createTextField(param1,param2,param3,18,12,BUTTON_TEXT_COLOR,false,param5);
         var _loc7_:TextFormat = _loc6_.defaultTextFormat;
         _loc7_.font = LangUtil.get("COMMON_FONT");
         _loc7_.size = 12;
         _loc7_.bold = false;
         _loc7_.color = BUTTON_TEXT_COLOR;
         _loc7_.align = param5;
         _loc6_.defaultTextFormat = _loc7_;
         _loc6_.setTextFormat(_loc7_);
         _loc6_.filters = BaseUtil.getGlowFilter(6824704);
         return _loc6_;
      }
      
      private function createTextField(param1:Number, param2:Number, param3:Number, param4:Number, param5:int = 12, param6:uint = 16777215, param7:Boolean = false, param8:String = "left", param9:Boolean = false) : TextField
      {
         var _loc10_:TextFormat = new TextFormat();
         _loc10_.size = param5;
         _loc10_.color = param6;
         _loc10_.bold = param7;
         _loc10_.align = param8;
         var _loc11_:TextField = new TextField();
         _loc11_.defaultTextFormat = _loc10_;
         _loc11_.setTextFormat(_loc10_);
         _loc11_.x = param1;
         _loc11_.y = param2;
         _loc11_.width = param3;
         _loc11_.height = param4;
         _loc11_.mouseEnabled = false;
         _loc11_.selectable = false;
         _loc11_.multiline = param9;
         _loc11_.wordWrap = param9;
         if(!param9)
         {
            _loc11_.autoSize = TextFieldAutoSize.NONE;
         }
         return _loc11_;
      }
      
      private function createUI() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc6_:TextField = null;
         var _loc7_:int = 0;
         background = new MWindow_background();
         background.width = 900;
         background.height = 626;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         _loc1_ = new MYellow_background();
         _loc1_.width = 888;
         _loc1_.height = 580;
         _loc1_.x = 6;
         _loc1_.y = 39;
         addChild(_loc1_);
         _loc2_ = this.createPanel(330,146);
         _loc2_.x = 16;
         _loc2_.y = 50;
         addChild(_loc2_);
         this._bossPreviewHolder = new Sprite();
         this._bossPreviewHolder.x = 0;
         this._bossPreviewHolder.y = 14;
         _loc2_.addChild(this._bossPreviewHolder);
         this._debugTf = this.createTextField(12,8,306,56,10,16764074,false,TextFormatAlign.LEFT,true);
         this._debugTf.text = "";
         this._debugTf.border = true;
         this._debugTf.borderColor = 6684672;
         this._debugTf.background = true;
         this._debugTf.backgroundColor = 1118481;
         this._debugTf.alpha = 0.92;
         this._debugTf.mouseEnabled = false;
         this._debugTf.visible = false;
         _loc2_.addChild(this._debugTf);
         this._bossNameTf = this.createTextField(20,-2,290,24,12,BUTTON_TEXT_COLOR,false,TextFormatAlign.CENTER);
         this._bossNameTf.filters = BaseUtil.getGlowFilter(6824704);
         _loc2_.addChild(this._bossNameTf);
         this._bossStateTf = this.createTextField(20,129,290,24,12,BUTTON_TEXT_COLOR,false,TextFormatAlign.CENTER);
         this._bossStateTf.filters = BaseUtil.getGlowFilter(6824704);
         _loc2_.addChild(this._bossStateTf);
         _loc3_ = this.createPanel(330,332);
         _loc3_.x = 16;
         _loc3_.y = 202;
         addChild(_loc3_);
         this.createSectionTitle(_loc3_,"奖 励",54,12,220);
         this.addDamageRewardLine(_loc3_,48,"累计伤害100,000");
         this.addDamageRewardLine(_loc3_,92,"累计伤害200,000");
         this.addDamageRewardLine(_loc3_,136,"累计伤害500,000");
         this.addDamageRewardLine(_loc3_,180,"累计伤害1,000,000");
         this.addDamageRewardLine(_loc3_,224,"累计伤害9,999,999");
         this.addKillRewardRow(_loc3_,276);
         _loc4_ = this.createPanel(330,60);
         _loc4_.x = 16;
         _loc4_.y = 540;
         addChild(_loc4_);
         this.createSectionTitle(_loc4_,"下一轮BOSS刷新时间",36,4,258);
         this._countdownLabelTf = this.createTextField(16,32,62,18,12,16773836,false,TextFormatAlign.LEFT);
         this._countdownLabelTf.text = "倒计时：";
         this._countdownLabelTf.filters = BaseUtil.getGlowFilter(6824704);
         _loc4_.addChild(this._countdownLabelTf);
         this._countdownTf = this.createTextField(74,32,88,18,12,BUTTON_TEXT_COLOR,false,TextFormatAlign.LEFT);
         this._countdownTf.filters = BaseUtil.getGlowFilter(6824704);
         _loc4_.addChild(this._countdownTf);
         this._nextRefreshTf = this.createTextField(154,32,162,18,12,14540253,false,TextFormatAlign.LEFT);
         this._nextRefreshTf.filters = BaseUtil.getGlowFilter(6824704);
         _loc4_.addChild(this._nextRefreshTf);
         _loc5_ = this.createPanel(520,560);
         _loc5_.x = 364;
         _loc5_.y = 50;
         addChild(_loc5_);
         this.createHeader(_loc5_,"本轮伤害排名",200);
         this._refreshRankBtn = this.createSmallButton(428,14,76,"刷新数据","refresh_rank",this.onClickRefreshRank);
         _loc5_.addChild(this._refreshRankBtn);
         _loc6_ = this.createRankTextField(20,60,36,20,TextFormatAlign.CENTER);
         _loc6_.text = "名次";
         _loc5_.addChild(_loc6_);
         _loc6_ = this.createRankTextField(62,60,186,20,TextFormatAlign.CENTER);
         _loc6_.text = "玩家名字";
         _loc5_.addChild(_loc6_);
         _loc6_ = this.createRankTextField(250,60,62,20,TextFormatAlign.CENTER);
         _loc6_.text = "等级";
         _loc5_.addChild(_loc6_);
         _loc6_ = this.createRankTextField(322,60,92,20,TextFormatAlign.CENTER);
         _loc6_.text = "伤害量";
         _loc5_.addChild(_loc6_);
         _loc6_ = this.createRankTextField(416,60,58,20,TextFormatAlign.CENTER);
         _loc6_.text = "操作";
         _loc5_.addChild(_loc6_);
         _loc7_ = 0;
         while(_loc7_ < 20)
         {
            this.addRankRow(_loc5_,90 + _loc7_ * 22,_loc7_);
            _loc7_++;
         }
         _loc6_ = this.createRankTextField(20,534,36,18,TextFormatAlign.CENTER);
         _loc6_.text = "排名";
         _loc5_.addChild(_loc6_);
         this._myRankTf = this.createRankTextField(62,534,186,18,TextFormatAlign.CENTER);
         _loc5_.addChild(this._myRankTf);
         _loc6_ = this.createRankTextField(250,534,62,18,TextFormatAlign.CENTER);
         _loc6_.text = "我的伤害";
         _loc5_.addChild(_loc6_);
         this._myDamageTf = this.createRankTextField(322,534,92,18,TextFormatAlign.CENTER);
         _loc5_.addChild(this._myDamageTf);
         this._gotoBossBtn = this.createSmallButton(420,536,96,"前往Boss攻坚","goto_boss",this.onClickGotoBoss);
         _loc5_.addChild(this._gotoBossBtn);
         this._worshipCostTf = this.createTextField(210,534,194,14,10,14540253,false,TextFormatAlign.RIGHT);
         this._worshipCostTf.visible = false;
         _loc5_.addChild(this._worshipCostTf);
      }
      
      private function formatRemainTime(param1:int) : String
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1 < 0)
         {
            param1 = 0;
         }
         _loc2_ = int(param1 / 3600);
         _loc3_ = int(param1 % 3600 / 60);
         _loc4_ = int(param1 % 60);
         return (_loc2_ < 10 ? "0" : "") + _loc2_ + ":" + (_loc3_ < 10 ? "0" : "") + _loc3_ + ":" + (_loc4_ < 10 ? "0" : "") + _loc4_;
      }
      
      private function formatRefreshDateTime(param1:Date) : String
      {
         var _loc2_:int = param1.fullYear;
         var _loc3_:int = param1.month + 1;
         var _loc4_:int = param1.date;
         var _loc5_:int = param1.hours;
         var _loc6_:int = param1.minutes;
         var _loc7_:int = param1.seconds;
         return "下次刷新：" + _loc2_ + "-" + (_loc3_ < 10 ? "0" : "") + _loc3_ + "-" + (_loc4_ < 10 ? "0" : "") + _loc4_ + " " + (_loc5_ < 10 ? "0" : "") + _loc5_ + ":" + (_loc6_ < 10 ? "0" : "") + _loc6_ + ":" + (_loc7_ < 10 ? "0" : "") + _loc7_;
      }
      
      private function onClickReward(param1:MouseEvent) : void
      {
         var _loc2_:String = param1.currentTarget.name;
         if(_loc2_.indexOf("damage_reward_") == 0)
         {
            API.client.requestWorldBossClaimDamage(int(_loc2_.split("_")[2]));
         }
         else if(_loc2_ == "kill_reward")
         {
            API.client.requestWorldBossClaimKill();
         }
      }
      
      private function onClickWorship(param1:MouseEvent) : void
      {
         var _loc2_:String = param1.currentTarget.name;
         var _loc3_:Array = _loc2_.split("_");
         var _loc4_:int = 0;
         if(_loc3_.length >= 2)
         {
            _loc4_ = int(_loc3_[1]);
            if(_loc4_ == API.dataCenter.stats.id)
            {
               API.ui.addNotice("你真的有点自恋了...");
               return;
            }
            API.ui.clickCharacter(_loc4_);
         }
      }
      
      private function onClickRankWorship(param1:MouseEvent) : void
      {
         this.onClickWorship(param1);
      }
      
      private function onClickGotoBoss(param1:MouseEvent) : void
      {
         if(!this.tryEnterButtonCooldown())
         {
            return;
         }
         if(this._currentBossMapId <= 0)
         {
            API.ui.addNotice("世界Boss地图未配置");
            return;
         }
         API.guajiHandler.isStart = false;
         API.characterHandler.MovePlayerToMap(this._currentBossMapId);
      }
      
      private function onClickRefreshRank(param1:MouseEvent) : void
      {
         if(!this.tryEnterButtonCooldown())
         {
            return;
         }
         this.requestPanelRefresh();
      }
      
      private function tryEnterButtonCooldown() : Boolean
      {
         var _loc1_:int = getTimer();
         if(_loc1_ < this._buttonCooldownUntil)
         {
            return false;
         }
         this._buttonCooldownUntil = _loc1_ + 1500;
         return true;
      }
      
      private function onCountdown(param1:TimerEvent) : void
      {
         if(this._remainSeconds > 0)
         {
            --this._remainSeconds;
         }
         if(this._remainSeconds <= 0 && !this._zeroRefreshSent)
         {
            this._zeroRefreshSent = true;
            this.requestPanelRefresh();
         }
         this._countdownTf.text = this.formatRemainTime(this._remainSeconds);
         if(this._debugTf)
         {
            this._debugTf.text = "DBG 0424\nNET=" + DEBUG_NET_MARK + " HANDLER=" + DEBUG_HANDLER_MARK + "\nUI=" + DEBUG_UI_MARK;
         }
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.startPanelRefreshTimer();
         this.requestPanelRefresh();
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this._panelRequestPending = false;
         if(this._countdownTimer)
         {
            this._countdownTimer.stop();
            this._countdownTimer.removeEventListener(TimerEvent.TIMER,this.onCountdown);
            this._countdownTimer = null;
         }
         this.stopPanelRefreshTimer();
      }
      
      private function startPanelRefreshTimer() : void
      {
         if(this._panelRefreshTimer == null)
         {
            this._panelRefreshTimer = new Timer(3000);
            this._panelRefreshTimer.addEventListener(TimerEvent.TIMER,this.onPanelRefresh,false,0,true);
         }
         this._panelRefreshTimer.reset();
         this._panelRefreshTimer.start();
      }
      
      private function stopPanelRefreshTimer() : void
      {
         if(this._panelRefreshTimer)
         {
            this._panelRefreshTimer.stop();
         }
      }
      
      private function onPanelRefresh(param1:TimerEvent) : void
      {
         this.requestPanelRefresh();
      }
      
      private function requestPanelRefresh() : void
      {
         if(stage && visible && !this._panelRequestPending)
         {
            this._panelRequestPending = true;
            API.client.requestWorldBossPanel();
         }
      }
      
      public function setBossInfo(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:Boolean = false;
         if(!param1)
         {
            return;
         }
         if(param1.hasOwnProperty("mapId"))
         {
            this._currentBossMapId = int(param1.mapId);
         }
         this._bossNameTf.text = Boolean(param1.bossName) ? param1.bossName : (Boolean(param1.name) ? param1.name : "世界BOSS");
         _loc3_ = Boolean(param1.enabled) || Boolean(param1.alive);
         if(Boolean(param1.bossState))
         {
            _loc2_ = param1.bossState;
         }
         else if(Boolean(param1.alive))
         {
            _loc2_ = "当前状态：已刷新";
         }
         else if(Boolean(param1.enabled))
         {
            _loc2_ = "当前状态：未刷新";
         }
         else
         {
            _loc2_ = "当前状态：未开启";
         }
         this.setBossState(_loc2_,_loc3_);
         if(!this._previewDisplay)
         {
            this.applyDefaultPreview();
         }
      }
      
      private function setBossState(param1:String, param2:Boolean) : void
      {
         var _loc3_:TextFormat = this._bossStateTf.defaultTextFormat;
         this._bossStateTf.text = param1;
         this._bossStateTf.textColor = param2 ? 65382 : 16724787;
         _loc3_.color = this._bossStateTf.textColor;
         this._bossStateTf.defaultTextFormat = _loc3_;
         this._bossStateTf.setTextFormat(_loc3_);
      }
      
      private function clearBossPreview() : void
      {
         if(this._previewDisplay && this._previewDisplay.parent)
         {
            this._previewDisplay.parent.removeChild(this._previewDisplay);
         }
         this._previewDisplay = null;
      }
      
      private function setBossPreview(param1:DisplayObject) : void
      {
         var _loc2_:Number = Number(NaN);
         var _loc3_:Number = Number(NaN);
         var _loc4_:Number = Number(NaN);
         var _loc5_:Number = 325;
         var _loc6_:Number = 112;
         if(this._previewDisplay && this._previewDisplay.parent)
         {
            this._previewDisplay.parent.removeChild(this._previewDisplay);
         }
         this._previewDisplay = param1;
         if(!this._previewDisplay)
         {
            return;
         }
         if(this._previewDisplay.width > 0 && this._previewDisplay.height > 0)
         {
            _loc2_ = _loc5_ / this._previewDisplay.width;
            _loc3_ = _loc6_ / this._previewDisplay.height;
            _loc4_ = Math.max(_loc2_,_loc3_);
            this._previewDisplay.scaleX = this._previewDisplay.scaleY = _loc4_;
         }
         this._bossPreviewHolder.scrollRect = new Rectangle(2,19,_loc5_,_loc6_);
         this._previewDisplay.x = 2 + (_loc5_ - this._previewDisplay.width) / 2;
         this._previewDisplay.y = 19 + (_loc6_ - this._previewDisplay.height) / 2;
         this._bossPreviewHolder.addChild(this._previewDisplay);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:Array = null;
         DEBUG_UI_MARK = "SETDATA";
         this._panelRequestPending = false;
         if(!param1)
         {
            this.setRankings([]);
            this.setMyInfo(null,null,null);
            this.renderDebugInfo(null,[]);
            return;
         }
         try
         {
            if(param1.hasOwnProperty("boss") && param1.boss)
            {
               this.setBossInfo(param1.boss);
               if(param1.boss.hasOwnProperty("remainSeconds"))
               {
                  this.setRemainTime(int(param1.boss.remainSeconds));
               }
            }
         }
         catch(error:Error)
         {
         }
         try
         {
            if(param1.hasOwnProperty("damageRewards"))
            {
               this.setDamageRewards(this.normalizeCollection(param1.damageRewards));
            }
         }
         catch(error:Error)
         {
         }
         try
         {
            if(param1.hasOwnProperty("killReward") && param1.killReward)
            {
               this.setKillReward(param1.killReward);
            }
            else if(param1.hasOwnProperty("killRewards"))
            {
               this.setKillReward(this.normalizeKillRewardConfig(this.normalizeCollection(param1.killRewards)));
            }
         }
         catch(error:Error)
         {
         }
         _loc2_ = [];
         try
         {
            if(param1.hasOwnProperty("rankings"))
            {
               DEBUG_UI_MARK = "RANKINGS_RAW_" + typeof param1.rankings;
               _loc2_ = this.normalizeCollection(param1.rankings);
               DEBUG_UI_MARK = "RANKINGS_LEN_" + (_loc2_ ? _loc2_.length : 0);
            }
         }
         catch(error:Error)
         {
            _loc2_ = [];
            DEBUG_UI_MARK = "RANKINGS_ERR";
         }
         this.setRankings(_loc2_);
         this.setMyInfo(param1.hasOwnProperty("myRank") ? param1.myRank : null,param1.hasOwnProperty("myDamage") ? param1.myDamage : null,param1.hasOwnProperty("worshipCost") ? param1.worshipCost : null);
         this.renderDebugInfo(param1,_loc2_);
         if(param1.hasOwnProperty("remainSeconds"))
         {
            this.setRemainTime(int(param1.remainSeconds));
         }
      }
      
      private function renderDebugInfo(param1:Object, param2:Array) : void
      {
         var _loc3_:Array = [];
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         if(!this._debugTf)
         {
            return;
         }
         if(!param1)
         {
            this._debugTf.text = "DBG: no payload";
            return;
         }
         _loc3_.push("DBG 排行=" + (param2 ? param2.length : 0) + " 我的排名=" + (param1.hasOwnProperty("myRank") ? param1.myRank : "-") + " 伤害=" + (param1.hasOwnProperty("myDamage") ? param1.myDamage : "-"));
         if(param2)
         {
            while(_loc5_ < param2.length && _loc5_ < 3)
            {
               _loc4_ = param2[_loc5_];
               if(_loc4_)
               {
                  _loc3_.push(_loc4_.rank + "." + _loc4_.name + " L" + _loc4_.level + " D=" + _loc4_.damage);
               }
               _loc5_++;
            }
         }
         if(_loc3_.length == 1)
         {
            _loc3_.push("未解析到排行数据");
         }
         this._debugTf.text = _loc3_.join("\n");
      }
      
      private function applyDefaultPreview() : void
      {
         var _loc1_:Loader = null;
         if(this._previewDisplay)
         {
            return;
         }
         _loc1_ = new Loader();
         _loc1_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onPreviewLoaded,false,0,true);
         _loc1_.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onPreviewLoadError,false,0,true);
         _loc1_.load(new URLRequest(Config.BASE_URL + "images/WorldBoss.jpg"));
      }
      
      private function onPreviewLoaded(param1:Event) : void
      {
         var _loc2_:Loader = param1.currentTarget.loader as Loader;
         if(_loc2_)
         {
            this.setBossPreview(_loc2_);
         }
      }
      
      private function onPreviewLoadError(param1:IOErrorEvent) : void
      {
      }
      
      public function setMyInfo(param1:*, param2:*, param3:*) : void
      {
         this._myRankTf.text = param1 == null || param1 == "" ? "未上榜" : param1;
         this._myDamageTf.text = param2 == null || param2 == "" ? "0" : param2;
         this._worshipCostTf.visible = false;
         this._worshipCostTf.text = "";
      }
      
      public function setRankings(param1:Array) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         while(_loc4_ < this._rankRows.length)
         {
            _loc2_ = this._rankRows[_loc4_];
            _loc3_ = Boolean(param1) && _loc4_ < param1.length ? param1[_loc4_] : null;
            _loc2_.rankTf.text = _loc3_ && _loc3_.rank != null && _loc3_.rank != "" ? _loc3_.rank : _loc4_ + 1;
            _loc2_.nameTf.text = _loc3_ && _loc3_.name != null && _loc3_.name != "" ? _loc3_.name : "虚位以待";
            _loc2_.levelTf.text = _loc3_ && _loc3_.level != null && _loc3_.level != "" ? _loc3_.level : "-";
            _loc2_.damageTf.text = _loc3_ && _loc3_.damage != null && _loc3_.damage != "" ? _loc3_.damage : "-";
            _loc2_.actionBtn.name = _loc3_ && _loc3_.hasOwnProperty("charId") ? "worship_" + _loc3_.charId : "worship_0";
            _loc2_.actionBtn.enabled = _loc3_ && _loc3_.hasOwnProperty("charId") && int(_loc3_.charId) > 0;
            if(_loc3_)
            {
               _loc2_.rankTf.textColor = BUTTON_TEXT_COLOR;
               if(_loc4_ == 0)
               {
                  _loc2_.nameTf.textColor = TOP_NAME_COLOR_1;
               }
               else if(_loc4_ == 1)
               {
                  _loc2_.nameTf.textColor = TOP_NAME_COLOR_2;
               }
               else if(_loc4_ == 2)
               {
                  _loc2_.nameTf.textColor = TOP_NAME_COLOR_3;
               }
               else
               {
                  _loc2_.nameTf.textColor = BUTTON_TEXT_COLOR;
               }
               _loc2_.levelTf.textColor = BUTTON_TEXT_COLOR;
               _loc2_.damageTf.textColor = BUTTON_TEXT_COLOR;
            }
            else
            {
               _loc2_.rankTf.textColor = BUTTON_TEXT_COLOR;
               _loc2_.nameTf.textColor = BUTTON_TEXT_COLOR;
               _loc2_.levelTf.textColor = BUTTON_TEXT_COLOR;
               _loc2_.damageTf.textColor = BUTTON_TEXT_COLOR;
            }
            _loc4_++;
         }
      }
      
      public function setRemainTime(param1:int) : void
      {
         var _loc2_:Date = null;
         this._remainSeconds = param1;
         this._zeroRefreshSent = param1 <= 0;
         this._countdownTf.text = this.formatRemainTime(this._remainSeconds);
         if(this._nextRefreshTf)
         {
            _loc2_ = new Date();
            _loc2_.time += Math.max(0,param1) * 1000;
            this._nextRefreshTf.text = this.formatRefreshDateTime(_loc2_);
         }
         if(this._countdownTimer == null)
         {
            this._countdownTimer = new Timer(1000);
            this._countdownTimer.addEventListener(TimerEvent.TIMER,this.onCountdown,false,0,true);
         }
         this._countdownTimer.reset();
         this._countdownTimer.start();
      }
      
      private function buildRewardItemsSignature(param1:Array) : String
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_];
            _loc5_ = int(_loc4_.hasOwnProperty("itemId") ? _loc4_.itemId : _loc4_.id);
            _loc2_.push(_loc5_ + "x" + int(_loc4_.count));
            _loc3_++;
         }
         return _loc2_.join("|");
      }
      
      private function buildDamageRewardSignature(param1:Object) : String
      {
         var _loc2_:* = undefined;
         var _loc3_:String = null;
         var _loc4_:Array = this.normalizeRewardItems(param1);
         _loc2_ = param1.hasOwnProperty("threshold") ? param1.threshold : (param1.hasOwnProperty("damage") ? param1.damage : "");
         if(param1.hasOwnProperty("desc") && param1.desc != null && param1.desc != "")
         {
            _loc3_ = param1.desc;
         }
         else if(_loc2_ !== null && _loc2_ !== "")
         {
            _loc3_ = "累计伤害" + this.formatRewardNumber(_loc2_);
         }
         else
         {
            _loc3_ = "-";
         }
         return _loc3_ + "#" + (param1.hasOwnProperty("claimed") && Boolean(param1.claimed) ? 1 : 0) + "#" + (param1.hasOwnProperty("canGain") && Boolean(param1.canGain) ? 1 : 0) + "#" + (_loc4_ ? this.buildRewardItemsSignature(_loc4_) : "");
      }
      
      private function buildKillRewardSignature(param1:Object) : String
      {
         var _loc2_:Array = this.normalizeRewardItems(param1);
         return (param1 && param1.hasOwnProperty("claimed") && Boolean(param1.claimed) ? 1 : 0) + "#" + (param1 && param1.hasOwnProperty("canGain") && Boolean(param1.canGain) ? 1 : 0) + "#" + (_loc2_ ? this.buildRewardItemsSignature(_loc2_) : "");
      }
      
      public function setDamageRewards(param1:Array) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:ItemData = null;
         var _loc8_:Array = null;
         var _loc9_:* = null;
         while(_loc4_ < this._damageRewardRows.length)
         {
            _loc2_ = this._damageRewardRows[_loc4_];
            if(Boolean(param1) && _loc4_ < param1.length)
            {
               if(this._damageRewardCache[_loc4_] == this.buildDamageRewardSignature(param1[_loc4_]))
               {
                  _loc4_++;
                  continue;
               }
            }
            else if(this._damageRewardCache[_loc4_] == "__default__")
            {
               _loc4_++;
               continue;
            }
            if(Boolean(param1) && _loc4_ < param1.length)
            {
               _loc9_ = param1[_loc4_].hasOwnProperty("threshold") ? param1[_loc4_].threshold : (param1[_loc4_].hasOwnProperty("damage") ? param1[_loc4_].damage : null);
               _loc3_ = null;
               if(param1[_loc4_].hasOwnProperty("desc") && param1[_loc4_].desc != null && param1[_loc4_].desc != "")
               {
                  _loc3_ = param1[_loc4_].desc;
               }
               else if(_loc9_ != null)
               {
                  _loc3_ = "累计伤害" + this.formatRewardNumber(_loc9_);
               }
               _loc2_.descTf.text = _loc3_ != null ? _loc3_ : "-";
            }
            else
            {
               switch(_loc4_)
               {
                  case 0:
                     _loc2_.descTf.text = "累计伤害100,000";
                     break;
                  case 1:
                     _loc2_.descTf.text = "累计伤害200,000";
                     break;
                  case 2:
                     _loc2_.descTf.text = "累计伤害500,000";
                     break;
                  case 3:
                     _loc2_.descTf.text = "累计伤害1,000,000";
                     break;
                  case 4:
                     _loc2_.descTf.text = "累计伤害9,999,999";
                     break;
                  default:
                     _loc2_.descTf.text = "-";
               }
            }
            if(Boolean(param1) && _loc4_ < param1.length)
            {
               if(param1[_loc4_].hasOwnProperty("claimed") && Boolean(param1[_loc4_].claimed))
               {
                  _loc2_.btn.text = "已领取";
                  _loc2_.btn.enabled = false;
               }
               else
               {
                  _loc2_.btn.text = param1[_loc4_].hasOwnProperty("canGain") && Boolean(param1[_loc4_].canGain) ? "领取" : "未达成";
                  _loc2_.btn.enabled = param1[_loc4_].hasOwnProperty("canGain") && Boolean(param1[_loc4_].canGain);
               }
            }
            else
            {
               _loc2_.btn.text = "未达成";
               _loc2_.btn.enabled = false;
            }
            _loc5_ = _loc2_.cells as Array;
            _loc6_ = 0;
            _loc8_ = Boolean(param1) && _loc4_ < param1.length ? this.normalizeRewardItems(param1[_loc4_]) : null;
            while(_loc6_ < _loc5_.length)
            {
               _loc5_[_loc6_].itemData = null;
               if(_loc8_ && _loc6_ < _loc8_.length)
               {
                  try
                  {
                     _loc7_ = ItemFactory.createSingleItem(int(_loc8_[_loc6_].hasOwnProperty("itemId") ? _loc8_[_loc6_].itemId : _loc8_[_loc6_].id));
                     _loc7_.count = int(_loc8_[_loc6_].count);
                     _loc7_.canTrade = false;
                     _loc5_[_loc6_].itemData = _loc7_;
                     _loc5_[_loc6_].countLabel.text = _loc7_.count > 1 ? _loc7_.count : " ";
                  }
                  catch(error:Error)
                  {
                     _loc5_[_loc6_].itemData = null;
                     _loc5_[_loc6_].countLabel.text = " ";
                  }
               }
               else
               {
                  _loc5_[_loc6_].countLabel.text = " ";
               }
               _loc6_++;
            }
            if(Boolean(param1) && _loc4_ < param1.length)
            {
               this._damageRewardCache[_loc4_] = this.buildDamageRewardSignature(param1[_loc4_]);
            }
            else
            {
               this._damageRewardCache[_loc4_] = "__default__";
            }
            _loc4_++;
         }
      }
      
      public function setKillReward(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:ItemData = null;
         var _loc5_:Array = null;
         if(!this._killRewardRow)
         {
            return;
         }
         if(this._killRewardCache == this.buildKillRewardSignature(param1))
         {
            return;
         }
         if(param1 && param1.hasOwnProperty("claimed") && Boolean(param1.claimed))
         {
            this._killRewardRow.btn.text = "已领取";
            this._killRewardRow.btn.enabled = false;
         }
         else
         {
            this._killRewardRow.btn.text = param1 && param1.hasOwnProperty("canGain") && Boolean(param1.canGain) ? "领取" : "未达成";
            this._killRewardRow.btn.enabled = param1 && param1.hasOwnProperty("canGain") && Boolean(param1.canGain);
         }
         _loc2_ = this._killRewardRow.cells as Array;
         _loc5_ = param1 ? this.normalizeRewardItems(param1) : null;
         while(_loc3_ < _loc2_.length)
         {
            _loc2_[_loc3_].itemData = null;
            if(_loc5_ && _loc3_ < _loc5_.length)
            {
               try
               {
                  _loc4_ = ItemFactory.createSingleItem(int(_loc5_[_loc3_].hasOwnProperty("itemId") ? _loc5_[_loc3_].itemId : _loc5_[_loc3_].id));
                  _loc4_.count = int(_loc5_[_loc3_].count);
                  _loc4_.canTrade = false;
                  _loc2_[_loc3_].itemData = _loc4_;
                  _loc2_[_loc3_].countLabel.text = _loc4_.count > 1 ? _loc4_.count : " ";
               }
               catch(error:Error)
               {
                  _loc2_[_loc3_].itemData = null;
                  _loc2_[_loc3_].countLabel.text = " ";
               }
            }
            else
            {
               _loc2_[_loc3_].countLabel.text = " ";
            }
            _loc3_++;
         }
         this._killRewardCache = this.buildKillRewardSignature(param1);
      }
   }
}

