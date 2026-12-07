package com.mxw.uifl.controls.activityTask
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.client.Client;
   import com.mxw.map.Map;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.pvp.PvpManager;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.setTimeout;
   
   public class ActivityTaskPaneCell extends Sprite
   {
      
      private var _totalNum:int;
      
      private var nextX:uint = 30;
      
      private var openTxt:MLabel;
      
      private var _data:Object = new Object();
      
      private var desTxt:MLabel;
      
      private var completeMC:MovieClip;
      
      private var birdMC:MovieClip;
      
      private var countTxt:MLabel;
      
      private var nameTxt:MLabel;
      
      private var hLine:LineHPicF;
      
      public function ActivityTaskPaneCell()
      {
         super();
         this.loadSwf();
      }
      
      private function onOpenTextOver(param1:MouseEvent) : void
      {
         this.openTxt.color = UIConfig.UI_RED;
      }
      
      private function onOpenTextOut(param1:MouseEvent) : void
      {
         this.openTxt.color = UIConfig.UI_BLUE;
      }
      
      private function loadSwf() : void
      {
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_ActivityTask_RedBird",true);
         if(_loc1_.content)
         {
            this.onLoadComplete(null);
         }
         else
         {
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onLoadComplete);
         }
      }
      
      private function onOpen(param1:MouseEvent) : void
      {
         if(this._data.hasOwnProperty("itemName"))
         {
            switch(this._data.itemName)
            {
               case "boss":
                  if(!API.ui.content.wangBossWindow)
                  {
                     Client.getInstance().requestWangList();
                  }
                  else
                  {
                     API.ui.content.setDOShow(UIConfig.WANG_BOSS_WINDOW,false);
                  }
                  break;
               case "pvp":
                  if(API.dataCenter.stats.level >= PvpManager.PVP_ENTER_LEVEL && PvpManager.getInstance().isOpen)
                  {
                     PvpManager.getInstance().showPvpWindow();
                  }
                  else if(API.dataCenter.stats.level < PvpManager.PVP_ENTER_LEVEL)
                  {
                     API.ui.addNotice(CN.LEVEL_LIMITED);
                  }
                  else
                  {
                     API.ui.addNotice(CN.JINGJICHANG_WEIKAIFANG);
                  }
                  break;
               case "yizhi":
                  if(API.dataCenter.stats.level >= YiZhiManager.LIMIT_LEVEL)
                  {
                     SwitchController.showYiZhiPackWindow();
                  }
                  else
                  {
                     API.ui.addNotice(CN.LEVEL_LIMITED);
                  }
                  break;
               case "jiazu":
                  if(!FamillyManager.getInstance().hasFamilly)
                  {
                     FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_LIST_WINDOW);
                  }
                  else
                  {
                     FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_GONG_XIAN_WINDOW);
                  }
            }
         }
      }
      
      public function setCount(param1:int) : void
      {
         this.countTxt.text = "(" + param1.toString() + "/" + this._totalNum.toString() + ")";
         if(param1 >= this._totalNum)
         {
            this.setMcVisible(false);
         }
      }
      
      private function onClickBirdMC(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:CashShopWindowEvent = null;
         if(API.map.nowInCopy)
         {
            API.ui.addNotice(CN.REMITMAP_WINDOW_FUBEN_BUNENG_CHUANSONG);
            return;
         }
         if(API.map.nowInZhanChang)
         {
            API.ui.addNotice(CN.REMITMAP_WINDOW_ZHANDOU_BUNENG_CHUANSONG);
            return;
         }
         if(this._data.hasOwnProperty("targetId"))
         {
            _loc2_ = Map.getInstance().data.id;
            _loc3_ = StringTool.getNpcLocation(this._data.targetId);
            if(API.dataCenter.isBagExistItem(16000010) > 0 && _loc2_ != _loc3_)
            {
               ActivityTaskManager.getInstance().startTransfer(this._data.targetId,_loc3_);
            }
            else if(_loc2_ == _loc3_)
            {
               API.ui.addNotice(CN.SAME_MAP_WITH_NPC);
               API.characterHandler.MovePlayerToNpc(this._data.targetId);
            }
            else
            {
               API.ui.addNotice(CN.BIRD_OUT_COUNT);
               _loc4_ = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
               _loc4_.id = StringTool.getmapmoveInfo().itemid;
               EventManager.dispatchEvent(_loc4_);
            }
         }
      }
      
      public function destroy() : void
      {
         this._data = {};
      }
      
      private function creatUI() : void
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.LEFT;
         _loc1_.size = 12;
         _loc1_.bold = true;
         this.nameTxt = new MLabel();
         this.nameTxt.x = this.nextX;
         this.nameTxt.y = 10;
         this.nameTxt.textFormat = _loc1_;
         this.nameTxt.adjustContent = false;
         this.nameTxt.width = 68;
         this.nameTxt.height = 20;
         addChild(this.nameTxt);
         this.nextX += this.nameTxt.width + 5;
         this.desTxt = this.createTF(130,UIConfig.UI_WHITE);
         this.desTxt.x = this.nextX;
         this.desTxt.y = 10;
         this.desTxt.adjustContent = false;
         this.desTxt.width = 130;
         this.desTxt.height = 20;
         addChild(this.desTxt);
         this.nextX += this.desTxt.width + 5;
         this.countTxt = this.createTF(40,UIConfig.UI_GREEN);
         this.countTxt.x = this.nextX;
         this.countTxt.y = 10;
         this.countTxt.adjustContent = false;
         this.countTxt.width = 40;
         this.countTxt.height = 20;
         addChild(this.countTxt);
         this.nextX += this.countTxt.width + 5;
         this.openTxt = this.createTF(40,UIConfig.UI_BLUE);
         this.openTxt.x = this.nextX;
         this.openTxt.y = 10;
         this.openTxt.adjustContent = false;
         this.openTxt.width = 30;
         this.openTxt.height = 20;
         this.openTxt.addEventListener(MouseEvent.MOUSE_OVER,this.onOpenTextOver,false,0,true);
         this.openTxt.addEventListener(MouseEvent.MOUSE_OUT,this.onOpenTextOut,false,0,true);
         addChild(this.openTxt);
         this.nextX += this.openTxt.width;
         this.completeMC = new UISwfMovieClipAgent("UISwf_ActivityTask_TaskCompleted",true).mcIgnoreLoading;
         addChild(this.completeMC);
         this.completeMC.x = 285;
         this.completeMC.y = -7;
         this.completeMC.alpha = 0.9;
         this.completeMC.scaleX = this.completeMC.scaleY = 0.9;
         this.setMcVisible(true);
         this.hLine = new LineHPicF();
         this.hLine.width = 375;
         this.hLine.x = 5;
         this.hLine.y = 40;
         addChild(this.hLine);
      }
      
      private function onGoTo(param1:MouseEvent) : void
      {
         if(this._data.hasOwnProperty("targetId"))
         {
            API.characterHandler.MovePlayerToNpc(this._data.targetId);
         }
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:MovieClip = null;
         if(param1.hasOwnProperty("icon"))
         {
            _loc2_ = new MovieClip();
            _loc2_ = this.getIcon(param1.icon);
            _loc2_.x = 0;
            _loc2_.y = 3;
            addChild(_loc2_);
            switch(param1.icon)
            {
               case "UISwf_ActivityTask_BossBattle":
                  this._data.itemName = "boss";
                  break;
               case "UISwf_ActivityTask_ArenaBattle":
                  this._data.itemName = "pvp";
                  break;
               case "UISwf_ActivityTask_SpritePower":
                  this._data.itemName = "yizhi";
                  break;
               case "UISwf_ActivityTask_OurHonor":
                  this._data.itemName = "jiazu";
                  break;
               case "UISwf_ActivityTask_LianZhanCopy":
               case "UISwf_ActivityTask_Destiny":
               case "UISwf_ActivityTask_RenBattle":
               case "UISwf_ActivityTask_GoodGuys":
               case "UISwf_ActivityTask_SevenIsGood":
               case "UISwf_ActivityTask_CheckLuck":
               case "UISwf_ActivityTask_Run":
                  this._data.targetId = 18;
                  break;
               case "UISwf_ActivityTask_EscortTask":
                  this._data.targetId = 23;
            }
         }
         if(param1.hasOwnProperty("name"))
         {
            this.nameTxt.text = param1.name;
         }
         if(param1.hasOwnProperty("des"))
         {
            this.desTxt.text = param1.des;
         }
         if(param1.hasOwnProperty("count"))
         {
            this._totalNum = param1.count;
            ActivityTaskManager.getInstance().totalArr.push(this._totalNum);
            this.countTxt.text = "(0/" + param1.count.toString() + ")";
         }
         if(param1.hasOwnProperty("open"))
         {
            switch(param1.open)
            {
               case 0:
                  break;
               case 1:
                  this.openTxt.htmlText = "<a href=\"#\"><u>" + CN.OPEN_TASK + "</a>";
                  this.openTxt.buttonMode = true;
                  this.openTxt.addEventListener(MouseEvent.CLICK,this.onOpen,false,0,true);
                  break;
               case 2:
                  this.openTxt.htmlText = "<a href=\"#\"><u>" + CN.WORLD_MAP_QIANWANG + "</a>";
                  this.openTxt.buttonMode = true;
                  this.openTxt.addEventListener(MouseEvent.CLICK,this.onGoTo,false,0,true);
                  this.birdMC = new MovieClip();
                  this.birdMC = this.getIcon("UISwf_ActivityTask_RedBird");
                  this.birdMC.x = this.nextX;
                  this.birdMC.y = 3;
                  this.birdMC.buttonMode = true;
                  addChild(this.birdMC);
                  this.birdMC.addEventListener(MouseEvent.CLICK,this.onClickBirdMC,false,0,true);
            }
         }
      }
      
      private function createTF(param1:int, param2:uint, param3:int = 18) : MLabel
      {
         var format:TextFormat = null;
         var tf:MLabel = null;
         var width:int = param1;
         var color:uint = param2;
         var size:int = param3;
         format = new TextFormat();
         format.align = TextFormatAlign.LEFT;
         tf = BaseUtil.getLabel("",color);
         setTimeout(function():void
         {
            tf.textField.defaultTextFormat = format;
            tf.textField.setTextFormat(format);
         },100);
         tf.adjustContent = false;
         tf.width = width;
         tf.height = size;
         return tf;
      }
      
      private function getIcon(param1:String) : MovieClip
      {
         var _loc2_:MovieClip = null;
         return SwfLibManager.getInstance().getMovieclipFromClassname(param1);
      }
      
      private function setMcVisible(param1:Boolean) : void
      {
         this.openTxt.visible = param1;
         if(this.birdMC)
         {
            this.birdMC.visible = param1;
         }
         this.completeMC.visible = !param1;
      }
      
      private function onLoadComplete(param1:Event) : void
      {
         if(param1)
         {
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onLoadComplete);
         }
         this.creatUI();
      }
   }
}

