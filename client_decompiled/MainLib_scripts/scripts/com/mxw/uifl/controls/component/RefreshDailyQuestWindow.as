package com.mxw.uifl.controls.component
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.TimerManager;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class RefreshDailyQuestWindow extends UIWindow
   {
      
      private var _refreshQuestYuanBao:int = 10;
      
      private var _descField2:TextArea2;
      
      private var _autoRefreshBox:MCheckBox;
      
      private var _refreshBtn:MButton3;
      
      private var _stopBox:MCheckBox;
      
      private var _refreshLeftTime:Number = 600;
      
      private var _encourgaeField:StructuredText;
      
      private var _countDownLabel:MLabel;
      
      private var _starIcon:Sprite;
      
      private var _finishBtn:MButton3;
      
      private var _btnClicked:Boolean;
      
      private var _quest:QuestInfoData;
      
      private var _levelDescLabel:MLabel;
      
      private var _timeId:int;
      
      private var _levelLabel:MLabel;
      
      private var _descField:TextArea2;
      
      private var _itemCell:SimpleItemCell;
      
      private var _label:MLabel;
      
      private var _startBtn:MButton3;
      
      public function RefreshDailyQuestWindow()
      {
         super(355,407,true);
      }
      
      private function refreshHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         if(this._quest.richDegree >= 5)
         {
            return;
         }
         this.stopRefeshQuest();
         this._btnClicked = true;
         if(this._refreshLeftTime > 0)
         {
            if(QuestDataManager.getInstance().showRefreshQuestWindow)
            {
               _loc2_ = CN.replaceString(LangUtil.get("RIHUAN_REFRESH_QUEST_TIP"),this._refreshQuestYuanBao);
               MDialog.showCheckBoxDialog(_loc2_,false,this.sureToTiSheng,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
            }
            else
            {
               this.sureToTiSheng(true);
            }
         }
         else
         {
            QuestDataManager.getInstance().tiShengQuestEncourage(this._quest);
         }
      }
      
      public function updateDailyQuestWindow(param1:QuestInfoData) : void
      {
         if(Boolean(parent) && this._quest.questId == param1.questId)
         {
            this.quest = param1;
            if(this.quest.status == QuestInfoData.STATUS_COMPLETED)
            {
               API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,this.quest.questId);
               API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_FINISH_QUEST,this.quest.questId);
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_FINISH_QUEST,this.quest);
            }
         }
      }
      
      private function startHandler(param1:MouseEvent) : void
      {
         if(this._quest.status == QuestInfoData.STATUS_ACCEPTED)
         {
            QuestInfoData(this._quest).gotoQuestPoint();
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,this._quest.questId);
         }
         else if(this._quest.status == QuestInfoData.STATUS_COMPLETED)
         {
            API.ui.qusetClickText(3,this._quest.endNpcId);
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,this._quest.questId);
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_FINISH_QUEST,this._quest.questId);
         }
         onCloseBtnClick(null);
      }
      
      private function stopResfreshHandler(param1:MouseEvent) : void
      {
         UIConfig.userCfg.riHuan.stop = this._stopBox.selected;
      }
      
      private function autoRefreshQuest() : void
      {
         var _loc1_:Boolean = this._autoRefreshBox.selected;
         if(this._quest.richDegree >= 5)
         {
            this.stopRefeshQuest();
            _loc1_ = false;
         }
         if(_loc1_)
         {
            if(this._stopBox.selected && API.dataCenter.bandMoney < this._refreshQuestYuanBao)
            {
               API.ui.addNotice(LangUtil.get("RIHUAN_DIANQUAN_BUGOU"));
               this.stopRefeshQuest();
               return;
            }
            if(API.dataCenter.bandMoney >= this._refreshQuestYuanBao || API.dataCenter.cashMoney >= this._refreshQuestYuanBao)
            {
               clearTimeout(this._timeId);
               this._timeId = setTimeout(this.requestRefreshQuest,1000);
            }
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:DisplayObject = null;
         super.createChildren();
         title = CN.DAILY_QUSET_WINDOW_TITLE;
         this._label = BaseUtil.getLabel(LangUtil.get("RIHUAN_LABEL"),UIConfig.UI_ORANGE);
         this._label.setPosition(_contentBg.x + 6,_contentBg.y + 4);
         addChild(this._label);
         this._descField = new TextArea2();
         this._descField.hasGlow = true;
         this._descField.setPosition(_contentBg.x + 24,this._label.y + 20);
         this._descField.setSize(_contentBg.width - this._descField.x - 10,90);
         this._descField.text = LangUtil.get("RIHUAN_DESC_1");
         addChild(this._descField);
         _loc1_ = new LineHPicF();
         _loc1_.x = this._label.x;
         _loc1_.y = this._descField.y + this._descField.height;
         _loc1_.width = _contentBg.width - _loc1_.x * 2;
         addChild(_loc1_);
         this._descField2 = new TextArea2(UIConfig.UI_BLUE);
         this._descField2.hasGlow = true;
         this._descField2.paddingV = 0;
         this._descField2.setPosition(_loc1_.x,_loc1_.y + 4);
         this._descField2.setSize(340,40);
         addChild(this._descField2);
         _loc2_ = new MPane_background();
         _loc2_.x = this._label.x;
         _loc2_.y = this._descField2.y + this._descField2.height - 8;
         _loc2_.width = 330;
         _loc2_.height = 153;
         addChild(_loc2_);
         this._levelLabel = BaseUtil.getLabel(LangUtil.get("RIHUAN_LEVEL"),UIConfig.UI_GREEN);
         this._levelLabel.setPosition(_loc2_.x + 8,_loc2_.y + 8);
         addChild(this._levelLabel);
         this._starIcon = new Sprite();
         this._starIcon.x = this._levelLabel.x + this._levelLabel.width;
         this._starIcon.y = this._levelLabel.y + 2;
         addChild(this._starIcon);
         this._levelDescLabel = BaseUtil.getLabel(LangUtil.get("RIHUAN_LEVEL_DESC"),UIConfig.UI_GREEN);
         this._levelDescLabel.setPosition(this._levelLabel.x + 200,this._levelLabel.y);
         addChild(this._levelDescLabel);
         this._countDownLabel = BaseUtil.getLabel("",UIConfig.UI_ORANGE);
         this._countDownLabel.setPosition(this._levelLabel.x,_loc2_.y + _loc2_.height - 22);
         addChild(this._countDownLabel);
         this._autoRefreshBox = new MCheckBoxF();
         this._autoRefreshBox.text = LangUtil.get("RIHUAN_CHENK_LEBEL_1");
         this._autoRefreshBox.x = _loc2_.x;
         this._autoRefreshBox.y = _loc2_.y + _loc2_.height + 9;
         addChild(this._autoRefreshBox);
         this._autoRefreshBox.selected = UIConfig.userCfg.riHuan.auto;
         this._autoRefreshBox.addEventListener(MouseEvent.CLICK,this.autoResfreshHandler,false,0,true);
         this._stopBox = new MCheckBoxF();
         this._stopBox.text = LangUtil.get("RIHUAN_CHENK_LEBEL_2");
         this._stopBox.x = this._autoRefreshBox.x + this._autoRefreshBox.width + 4;
         this._stopBox.y = this._autoRefreshBox.y;
         addChild(this._stopBox);
         this._stopBox.selected = UIConfig.userCfg.riHuan.stop;
         this._autoRefreshBox.textColor = this._stopBox.textColor = UIConfig.UI_YELLOW;
         this._stopBox.addEventListener(MouseEvent.CLICK,this.stopResfreshHandler,false,0,true);
         this._finishBtn = BaseUtil.getButton(LangUtil.get("BUTTON_LI_JI_WAN_CHENG"));
         this._finishBtn.x = _loc2_.x + _loc2_.width - this._finishBtn.width - UIConfig.CONTENT_GAP;
         this._finishBtn.y = this._levelDescLabel.y + 20;
         this._finishBtn.addEventListener(MouseEvent.CLICK,this.finishedHandler,false,0,true);
         addChild(this._finishBtn);
         this._refreshBtn = BaseUtil.getButton(LangUtil.get("BUTTON_SHUA_XIN_REN_WU"));
         this._refreshBtn.x = 80;
         this._refreshBtn.y = _height - this._refreshBtn.height - UIConfig.BORDER_GAP;
         addChild(this._refreshBtn);
         this._refreshBtn.addEventListener(MouseEvent.CLICK,this.refreshHandler,false,0,true);
         this._startBtn = BaseUtil.getButton(CN.START_QUSET);
         this._startBtn.x = _width - this._startBtn.width - 80;
         this._startBtn.y = this._refreshBtn.y;
         addChild(this._startBtn);
         this._startBtn.addEventListener(MouseEvent.CLICK,this.startHandler,false,0,true);
      }
      
      private function autoResfreshHandler(param1:MouseEvent) : void
      {
         UIConfig.userCfg.riHuan.auto = this._autoRefreshBox.selected;
      }
      
      private function updateCountTime() : void
      {
         if(this._refreshLeftTime <= 0)
         {
            TimerManager.getInstance().remove(this.updateCountTime);
         }
         var _loc1_:int = this._refreshLeftTime / 60;
         var _loc2_:int = this._refreshLeftTime % 60;
         var _loc3_:String = (_loc1_ < 10 ? "0" + _loc1_ : _loc1_) + ":" + (_loc2_ < 10 ? "0" + _loc2_ : _loc2_);
         _loc3_ = CN.replaceString(LangUtil.get("RIHUAN_COUNT_DOWN_TEXT"),_loc3_);
         this._countDownLabel.text = _loc3_;
         if(this._refreshLeftTime > 0)
         {
            --this._refreshLeftTime;
         }
      }
      
      private function onDataCompelete(param1:Event) : void
      {
         var _loc7_:DisplayObject = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(param1)
         {
            this._quest.removeEventListener(QuestInfoData.DATA_COMPELETE,this.onDataCompelete);
         }
         this.destroy();
         this._descField2.htmlText = this.getQuestString();
         var _loc2_:String = LangUtil.get("RIHUAN_QUEST_ENCOURAGE_DESC");
         _loc2_ = "<font color=\'#ffffff\'>" + CN.replaceString(_loc2_,this._quest.require,this._quest.simpleEncourge) + "</font>";
         this._encourgaeField = new StructuredText(_loc2_,250);
         this._encourgaeField.x = this._levelLabel.x;
         this._encourgaeField.y = this._levelLabel.y + 20;
         addChild(this._encourgaeField);
         this._encourgaeField.filters = BaseUtil.getGlowFilter();
         var _loc3_:int = this._quest.richDegree;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc7_ = new StarLevelIconF();
            _loc7_.x = _loc4_ * _loc7_.width;
            this._starIcon.addChild(_loc7_);
            _loc4_++;
         }
         var _loc5_:int = 0;
         var _loc6_:int = int(this._quest.encourageItems.length);
         if(_loc6_ > 0)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc6_)
            {
               _loc8_ = int(this._quest.encourageItems[_loc4_].id);
               _loc9_ = int(this._quest.encourageItems[_loc4_].count);
               this.updateItemCell(_loc8_,_loc9_,_loc4_);
               _loc5_++;
               _loc4_++;
            }
         }
         else
         {
            this.updateItemCell(0,0,0);
         }
         this._refreshLeftTime = this._quest.remainSeconds;
         if(this._refreshLeftTime > 0)
         {
            TimerManager.getInstance().add(this.updateCountTime);
         }
         else
         {
            this.updateCountTime();
         }
      }
      
      private function stopRefeshQuest() : void
      {
         clearTimeout(this._timeId);
         this._btnClicked = false;
      }
      
      public function set quest(param1:QuestInfoData) : void
      {
         if(param1)
         {
            this._quest = param1;
            if(this._quest.isLoaded)
            {
               this.onDataCompelete(null);
            }
            else
            {
               this._quest.addEventListener(QuestInfoData.DATA_COMPELETE,this.onDataCompelete);
            }
            if(this._btnClicked)
            {
               this.autoRefreshQuest();
            }
         }
      }
      
      private function getQuestString() : String
      {
         var _loc1_:String = "";
         var _loc2_:String = "" + (this._quest.order < 10 ? "" + this._quest.order : this._quest.order);
         var _loc3_:String = "" + (this._quest.finishCount < 10 ? "" + this._quest.finishCount : this._quest.finishCount);
         return CN.replaceString(CN.DAILY_QUEST,_loc2_,_loc3_);
      }
      
      public function get quest() : QuestInfoData
      {
         return this._quest;
      }
      
      private function sureToTiSheng(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         QuestDataManager.getInstance().showRefreshQuestWindow = !param1;
         this.requestRefreshQuest();
      }
      
      private function requestRefreshQuest() : void
      {
         QuestDataManager.getInstance().tiShengQuestEncourage(this._quest);
      }
      
      private function finishedHandler(param1:MouseEvent) : void
      {
         QuestDataManager.getInstance().finishOneDailyQuest(this._quest.questId);
      }
      
      public function destroy() : void
      {
         if(Boolean(this._encourgaeField) && Boolean(this._encourgaeField.parent))
         {
            removeChild(this._encourgaeField);
         }
         this._encourgaeField = null;
         while(this._starIcon.numChildren > 0)
         {
            this._starIcon.removeChildAt(0);
         }
         TimerManager.getInstance().remove(this.updateCountTime);
      }
      
      private function updateItemCell(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Object = null;
         if(Config.openZengHua)
         {
            if(!this._itemCell)
            {
               this._itemCell = new SimpleItemCell();
               this._itemCell.setPosition(this._countDownLabel.x + param3 * this._itemCell.width,this._countDownLabel.y - this._itemCell.height - UIConfig.TEXT_GAP);
               addChild(this._itemCell);
            }
            if(param1 > 0)
            {
               this._itemCell.itemData = ItemFactory.createSingleItem(param1);
            }
            else
            {
               _loc4_ = ImgUtil.getImg(ImgType.Etc,"flower");
               if(_loc4_)
               {
                  this._itemCell.itemData = ItemFactory.createSingleItem(ObjectAccessor.getFromObject(_loc4_,["itemid"]));
               }
            }
            this._itemCell.label = param2 + "";
            if(param2 <= 0)
            {
               this._itemCell.filters = Style.getDisableFilter();
            }
            else
            {
               this._itemCell.filters = null;
            }
         }
      }
   }
}

