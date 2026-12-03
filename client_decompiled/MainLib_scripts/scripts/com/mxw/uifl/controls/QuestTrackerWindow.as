package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.data.enums.BeginUIEffectType;
   import com.mxw.uifl.base.controls.GradientTextField;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.itemRenderer.QuestTrackerItemRenderer;
   import com.mxw.uifl.events.ActivityWindowEvent;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.BasicQuestInfoData;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import fl.containers.ScrollPane;
   import fl.controls.BaseButton;
   import fl.controls.LabelButton;
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.SpreadMethod;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.geom.Matrix;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class QuestTrackerWindow extends MWindow
   {
      
      public static const MAX_HEIGHT:Number = 180;
      
      private var _notAcceptBtn:ProgramButton;
      
      private var worldclickx:Number;
      
      private var worldclicky:Number;
      
      private var _currentTab:int;
      
      private var guideTipPane:GuideTipPane;
      
      private var _tempLinkDown:Boolean = false;
      
      private var _hotRect:Sprite;
      
      private var clickTimeOut:int = -1;
      
      private var _list:Sprite;
      
      private var _acceptBtn:ProgramButton;
      
      private var _currentBtn:MButton3;
      
      private var _width:Number = 184;
      
      private var _background:DisplayObject;
      
      private var _height:Number = 26;
      
      private var _expandBtn:MButton3;
      
      private var _aceceptQuestArr:Array = [];
      
      private var _contentPanel:ScrollPane;
      
      private var _notAceceptQuestArr:Array = [];
      
      private var playMoreTf:StructuredText;
      
      public function QuestTrackerWindow()
      {
         super();
         isDestroy = false;
         this.createUI();
         this._currentTab = QuestDataManager.TAB_ACCEPTED;
         this.setCurrentBtn(this._acceptBtn);
         this.isDrag = false;
         this._expandBtn.selected = true;
      }
      
      public function addQueset(param1:BasicQuestInfoData, param2:int) : void
      {
         var _loc3_:Array = null;
         if(!param1)
         {
            return;
         }
         if(!this.hasQuest(param1,param2))
         {
            _loc3_ = this.getCurrentData(param2);
            _loc3_.push(param1);
            if(this._expandBtn.selected)
            {
               this._contentPanel.visible = true;
            }
         }
         this.needUpdate(param2);
      }
      
      private function getCurrentData(param1:int) : Array
      {
         switch(param1)
         {
            case QuestDataManager.TAB_ACCEPTED:
               return this._aceceptQuestArr;
            case QuestDataManager.TAB_NOT_ACCEPTED:
               return this._notAceceptQuestArr;
            default:
               return null;
         }
      }
      
      private function createUI() : void
      {
         var _loc1_:GradientTextField = null;
         this._background = new TrackerTitleSKin();
         addChild(this._background);
         this._hotRect = new Sprite();
         addChild(this._hotRect);
         this._width = this._background.width;
         this._acceptBtn = new ProgramButton();
         _loc1_ = new GradientTextField(54);
         _loc1_.text = LangUtilUI.get("UI_1");
         var _loc2_:GradientTextField = new GradientTextField(54);
         _loc2_.colors = [15527148,11776947];
         _loc2_.text = LangUtilUI.get("UI_1");
         this._acceptBtn.setSkins(_loc1_,_loc2_);
         this._acceptBtn.x = 20;
         this._acceptBtn.addEventListener(MouseEvent.CLICK,this.selectedTabHandler,false,0,true);
         addChild(this._acceptBtn);
         if(_loc1_.isCut)
         {
            MToolTipText.createToolTip(API.stage,this._acceptBtn,LangUtilUI.get("UI_1"));
         }
         this._notAcceptBtn = new ProgramButton();
         _loc1_ = new GradientTextField(54);
         _loc1_.text = LangUtilUI.get("UI_2");
         _loc2_ = new GradientTextField(54);
         _loc2_.colors = [15527148,11776947];
         _loc2_.text = LangUtilUI.get("UI_2");
         this._notAcceptBtn.setSkins(_loc1_,_loc2_);
         this._notAcceptBtn.x = this._acceptBtn.x + 70;
         this._notAcceptBtn.addEventListener(MouseEvent.CLICK,this.selectedTabHandler,false,0,true);
         addChild(this._notAcceptBtn);
         if(_loc1_.isCut)
         {
            MToolTipText.createToolTip(API.stage,this._notAcceptBtn,LangUtilUI.get("UI_2"));
         }
         this._notAcceptBtn.y = this._acceptBtn.y = 3;
         this._expandBtn = new BranchButton();
         this._expandBtn.addEventListener(MouseEvent.CLICK,this.__showQuestList,false,0,true);
         addChild(this._expandBtn);
         this._expandBtn.y = 2;
         this._expandBtn.x = this._width - this._expandBtn.width - 4;
         this._hotRect.y = this._background.height;
         this._contentPanel = new ScrollPane();
         this._contentPanel.horizontalScrollPolicy = "off";
         this._contentPanel.width = this._width - 5;
         this._contentPanel.focusEnabled = false;
         this._contentPanel.addEventListener(KeyboardEvent.KEY_DOWN,this.keyDownHandler,false,1000,true);
         this._hotRect.addChild(this._contentPanel);
         this._hotRect.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOver);
         this._hotRect.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOut);
         this._hotRect.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseClickChatPane);
         addEventListener(TextEvent.LINK,this.linkHandler,false,0,true);
         this._list = new Sprite();
         this._contentPanel.source = this._list;
         this.playMoreTf = new StructuredText(CN.QUEST_TRACKER_KEWAN_NEIRONG,this._width);
         this.playMoreTf.addEventListener(TextEvent.LINK,this.onClickPlayMoreTf);
         this.playMoreTf.filters = BaseUtil.getGlowFilter();
         addChild(this.playMoreTf);
         this.playMoreTf.visible = false;
      }
      
      public function drawList() : void
      {
         CallaterManager.callater(this.drawListNow);
      }
      
      private function positionPlayMoreTf() : void
      {
         this.playMoreTf.y = this._expandBtn.selected ? this._height + 15 : this._hotRect.y + 5;
      }
      
      private function exeClickChatPane() : void
      {
         clearTimeout(this.clickTimeOut);
         this.clickTimeOut = -1;
         if(!this._tempLinkDown)
         {
            API.world.globalClick(this.worldclickx,this.worldclicky);
         }
         else
         {
            this._tempLinkDown = false;
         }
      }
      
      private function needUpdate(param1:int) : void
      {
         if(param1 == this._currentTab || this._currentTab == QuestDataManager.TAB_ACCEPTED)
         {
            this.drawList();
         }
      }
      
      public function hasQuest(param1:BasicQuestInfoData, param2:int) : Boolean
      {
         var _loc6_:Object = null;
         var _loc3_:Array = this.getCurrentData(param2);
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc3_[_loc5_];
            if(_loc6_.questId == param1.questId)
            {
               _loc3_[_loc5_] = param1;
               return true;
            }
            _loc5_++;
         }
         return false;
      }
      
      private function onMouseClickChatPane(param1:MouseEvent) : void
      {
         if(!(param1.target is BaseButton) && !(param1.target is LabelButton))
         {
            if(this.clickTimeOut != -1)
            {
               clearTimeout(this.clickTimeOut);
               this.clickTimeOut = -1;
            }
            this.worldclickx = API.world.mouseX;
            this.worldclicky = API.world.mouseY;
            this.clickTimeOut = setTimeout(this.exeClickChatPane,200);
         }
      }
      
      private function setCurrentBtn(param1:MButton3) : void
      {
         if(this._currentBtn)
         {
            this._currentBtn.enabled = true;
         }
         this._currentBtn = param1;
         this._currentBtn.enabled = false;
      }
      
      public function closeGuideTipPane(param1:GuideTipPaneEvent = null) : void
      {
         if(Boolean(this.guideTipPane) && contains(this.guideTipPane))
         {
            removeChild(this.guideTipPane);
         }
         this.guideTipPane = null;
         API.ui.content.menuPane.closeGuideTipPane(BeginUIEffectType.TASK_DETAIL);
      }
      
      override public function get height() : Number
      {
         if(!this._expandBtn.selected)
         {
            return this.playMoreTf.visible ? this._background.height + this.playMoreTf.height + 5 : this._background.height;
         }
         return this.playMoreTf.visible ? this._height + this.playMoreTf.height + 15 : this._height;
      }
      
      private function sortComprareFun(param1:Object, param2:Object) : int
      {
         if(param1.category.order < param2.category.order)
         {
            return -1;
         }
         if(param1.category.order == param2.category.order)
         {
            if(param1.requestLevel < param2.requestLevel)
            {
               return -1;
            }
            if(param1.requestLevel == param2.requestLevel)
            {
               return 0;
            }
            return 1;
         }
         return 1;
      }
      
      public function updateQueset(param1:Object, param2:int) : void
      {
         var _loc6_:Object = null;
         var _loc3_:Array = this.getCurrentData(param2);
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc3_[_loc5_];
            if(_loc6_.questId == param1.questId)
            {
               _loc3_[_loc5_] = param1;
            }
            _loc5_++;
         }
         this.needUpdate(param2);
      }
      
      public function showGuide(param1:int) : void
      {
         this.closeGuideTipPane();
         if(param1 == BeginUIEffectType.SEARCH_NPC && !GuideTipPane.isShowTip(this._aceceptQuestArr[0].questId))
         {
            return;
         }
         this._currentTab = QuestDataManager.TAB_ACCEPTED;
         this.drawList();
         this.guideTipPane = new GuideTipPane();
         this.guideTipPane.setDefaultTipData(param1,GuideTipPane.ARROW_DIRECTION_RIGHT);
         this.guideTipPane.x = -this.guideTipPane.width - 10;
         this.guideTipPane.y = 25;
         this.guideTipPane.addEventListener(GuideTipPaneEvent.CLOSE,this.closeGuideTipPane);
         addChild(this.guideTipPane);
      }
      
      private function drawListNow() : void
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:QuestInfoData = null;
         var _loc7_:QuestTrackerItemRenderer = null;
         var _loc8_:Number = Number(NaN);
         this._aceceptQuestArr = QuestDataManager.getInstance().startQuestions;
         this._notAceceptQuestArr = QuestDataManager.getInstance().waitQuestions;
         this.destroyAllQuests();
         if(QuestDataManager.getInstance().loadQuests.length > 0)
         {
            return;
         }
         var _loc1_:Array = this.getCurrentData(this._currentTab);
         _loc1_.sort(this.sortComprareFun);
         if(this._currentTab == QuestDataManager.TAB_ACCEPTED)
         {
            _loc3_ = [];
            _loc4_ = int(this._notAceceptQuestArr.length);
            _loc5_ = 0;
            while(_loc5_ < _loc4_)
            {
               _loc6_ = this._notAceceptQuestArr[_loc5_];
               if(_loc6_.questType == QuestInfoData.TRUNK_QUEST || _loc6_.isLoopQuest() || _loc6_.questType == QuestInfoData.HUODONG_QUEST || _loc6_.isHuSongQuest())
               {
                  _loc3_.push(_loc6_);
               }
               _loc5_++;
            }
            _loc3_.sort(this.sortComprareFun);
            _loc1_ = _loc3_.concat(_loc1_);
         }
         _loc4_ = int(_loc1_.length);
         var _loc2_:Number = 0;
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            _loc7_ = new QuestTrackerItemRenderer();
            _loc7_.parrentTab = this._currentTab;
            _loc7_.quest = _loc1_[_loc5_];
            _loc7_.y = _loc2_;
            this._list.addChild(_loc7_);
            _loc2_ += _loc7_.itemHeight;
            _loc5_++;
         }
         if(_loc4_ > 0)
         {
            _loc8_ = this._list.height + this._hotRect.y;
            if(_loc8_ > QuestTrackerWindow.MAX_HEIGHT)
            {
               _loc8_ = QuestTrackerWindow.MAX_HEIGHT;
            }
            this._contentPanel.height = _loc8_ - this._hotRect.y;
            this._height = _loc8_;
            this._expandBtn.enabled = true;
         }
         else
         {
            this._height = this._background.height;
            this._expandBtn.enabled = false;
         }
         this._contentPanel.update();
         this.positionPlayMoreTf();
         this.drawTrackerBg();
         dispatchEvent(new Event(Event.RESIZE));
      }
      
      private function drawTrackerBg() : void
      {
         this.graphics.clear();
         var _loc1_:String = GradientType.LINEAR;
         var _loc2_:Array = [4801347,4801347];
         var _loc3_:Array = [0.8,0];
         var _loc4_:Array = [0,255];
         var _loc5_:Matrix = new Matrix();
         _loc5_.createGradientBox(this.width,this.height,Math.PI / 2,0,0);
         var _loc6_:String = SpreadMethod.REFLECT;
         this.graphics.beginGradientFill(_loc1_,_loc2_,_loc3_,_loc4_,_loc5_,_loc6_);
         this.graphics.drawRoundRect(0,0,this.width,this.height,10);
         this.graphics.endFill();
      }
      
      private function __showQuestList(param1:Event) : void
      {
         this._hotRect.visible = this._contentPanel.visible = !this._expandBtn.selected;
         this._expandBtn.selected = !this._expandBtn.selected;
         this.positionPlayMoreTf();
         this.drawTrackerBg();
         dispatchEvent(new Event(Event.RESIZE));
      }
      
      private function onClickPlayMoreTf(param1:TextEvent) : void
      {
         if(API.ui.content.activityWindow)
         {
            API.ui.content.activityWindow.onCloseBtnClick(null);
            return;
         }
         var _loc2_:ActivityWindowEvent = new ActivityWindowEvent(ActivityWindowEvent.REQUEST_DATA);
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function removeData(param1:int, param2:int) : void
      {
         var _loc6_:Object = null;
         var _loc3_:Array = this.getCurrentData(param2);
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc3_[_loc5_];
            if(_loc6_.questId == param1)
            {
               _loc3_.splice(_loc5_,1);
               break;
            }
            _loc5_++;
         }
         this.needUpdate(param2);
         if(this._aceceptQuestArr.length == 0)
         {
            this.closeGuideTipPane();
         }
      }
      
      public function onEnterBattle(param1:Boolean) : void
      {
         this._expandBtn.selected = param1;
         this._expandBtn.enabled = !param1;
         this.__showQuestList(null);
         if(param1)
         {
            if(this.playMoreTf.parent)
            {
               removeChild(this.playMoreTf);
            }
         }
         else
         {
            addChild(this.playMoreTf);
         }
      }
      
      public function setQuests(param1:Array, param2:int) : void
      {
         if(!param1)
         {
            param1 = [];
         }
         if(param2 == QuestDataManager.TAB_ACCEPTED)
         {
            this._aceceptQuestArr = param1;
         }
         else if(param2 == QuestDataManager.TAB_NOT_ACCEPTED)
         {
            this._notAceceptQuestArr = param1;
         }
         this.needUpdate(param2);
      }
      
      public function removeAllData(param1:int) : void
      {
         var _loc2_:Array = this.getCurrentData(param1);
         _loc2_.splice(0,_loc2_.length);
      }
      
      override public function get width() : Number
      {
         return this._width;
      }
      
      private function onMouseOut(param1:Event) : void
      {
         API.world.stopGlobalMouseCapture();
      }
      
      private function keyDownHandler(param1:KeyboardEvent) : void
      {
         param1.stopImmediatePropagation();
         this.dispatchEvent(param1);
      }
      
      private function linkHandler(param1:Event) : void
      {
         this._tempLinkDown = true;
         this.closeGuideTipPane();
      }
      
      private function destroyAllQuests() : void
      {
         var _loc1_:QuestTrackerItemRenderer = null;
         while(this._list.numChildren > 0)
         {
            _loc1_ = this._list.removeChildAt(0) as QuestTrackerItemRenderer;
            _loc1_.destroy();
         }
      }
      
      private function onMouseOver(param1:Event) : void
      {
         API.world.startGlobalMouseCapture();
      }
      
      private function selectedTabHandler(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         this.setCurrentBtn(_loc2_);
         if(_loc2_ == this._notAcceptBtn)
         {
            this._currentTab = QuestDataManager.TAB_NOT_ACCEPTED;
            QuestDataManager.getInstance().getWaitQuestions();
            this.playMoreTf.visible = true;
         }
         else if(_loc2_ == this._acceptBtn)
         {
            this._currentTab = QuestDataManager.TAB_ACCEPTED;
            this.playMoreTf.visible = false;
         }
         this.drawList();
      }
   }
}

