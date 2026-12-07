package com.mxw.uifl.controls.component
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.BasicQuestInfoData;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class DailyQuestWindow extends UIWindow
   {
      
      private var _teShuEncourge:TextArea2;
      
      private var _trackTextArea:StructuredText;
      
      private var _cellContainer:Sprite;
      
      private var _cellContainerEx:Sprite;
      
      private var _quest:BasicQuestInfoData;
      
      private var _tiShengBtn:MButton3;
      
      private var _encourgeTextArea:TextArea2;
      
      private var _descTextArea:TextArea2;
      
      private var _textSkin:DisplayObject;
      
      private var _jiangDiNanDuBtn:MButton3;
      
      private var _startBtn:MButton3;
      
      public function DailyQuestWindow()
      {
         super(355,367,true);
      }
      
      public function updateDailyQuestWindow(param1:BasicQuestInfoData) : void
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
      
      public function set quest(param1:BasicQuestInfoData) : void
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
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         title = CN.DAILY_QUSET_WINDOW_TITLE;
         this._descTextArea = new TextArea2();
         this._descTextArea.hasGlow = true;
         this._descTextArea.paddingH = 6;
         this._descTextArea.paddingV = 4;
         this._descTextArea.setPosition(_contentBg.x,_contentBg.y);
         this._descTextArea.setSize(_contentBg.width + 24,90);
         addChild(this._descTextArea);
         this._textSkin = new MPane_background();
         this._textSkin.width = _contentBg.width - 8;
         this._textSkin.height = 145;
         this._textSkin.x = _contentBg.x + 4;
         this._textSkin.y = this._descTextArea.y + 70;
         addChild(this._textSkin);
         this._encourgeTextArea = new TextArea2();
         this._encourgeTextArea.hasGlow = true;
         this._encourgeTextArea.paddingH = 10;
         this._encourgeTextArea.paddingV = 4;
         this._encourgeTextArea.setPosition(_contentBg.x,_contentBg.y + 130);
         this._encourgeTextArea.width = _contentBg.width;
         this._encourgeTextArea.adjustContent = true;
         addChild(this._encourgeTextArea);
         _loc1_ = new LineHPicF();
         _loc1_.width = this._textSkin.width;
         _loc1_.x = this._textSkin.x;
         _loc1_.y = this._encourgeTextArea.y;
         addChild(_loc1_);
         this._teShuEncourge = new TextArea2();
         this._teShuEncourge.hasGlow = true;
         this._teShuEncourge.paddingH = 6;
         this._teShuEncourge.paddingV = 2;
         this._teShuEncourge.setPosition(_contentBg.x,this._textSkin.y + this._textSkin.height);
         this._teShuEncourge.width = _contentBg.width;
         this._teShuEncourge.adjustContent = true;
         addChild(this._teShuEncourge);
         this._cellContainer = new Sprite();
         this._cellContainer.x = _contentBg.x;
         addChild(this._cellContainer);
         this._cellContainerEx = new Sprite();
         this._cellContainerEx.x = _contentBg.x;
         addChild(this._cellContainerEx);
         this._jiangDiNanDuBtn = new MButtonF();
         this._jiangDiNanDuBtn.width = UIConfig.btn_width_six;
         this._jiangDiNanDuBtn.text = CN.DEBASE_DIFFICULTY_QUSET;
         this._jiangDiNanDuBtn.x = _contentBg.x + _contentBg.width - this._jiangDiNanDuBtn.width - 12;
         this._jiangDiNanDuBtn.y = this._textSkin.y + 30;
         addChild(this._jiangDiNanDuBtn);
         this._jiangDiNanDuBtn.addEventListener(MouseEvent.CLICK,this.jiangDiNanDuHandler,false,0,true);
         this._tiShengBtn = new MButtonF();
         this._tiShengBtn.width = UIConfig.btn_width_six;
         this._tiShengBtn.text = CN.EXALT_DIFFICULTY_QUSET;
         this._tiShengBtn.x = _contentBg.x + _contentBg.width - this._tiShengBtn.width - 12;
         this._tiShengBtn.y = this._textSkin.y + this._textSkin.height - this._tiShengBtn.height - UIConfig.CONTENT_GAP;
         addChild(this._tiShengBtn);
         this._tiShengBtn.addEventListener(MouseEvent.CLICK,this.tiShengHuiBaoHandler,false,0,true);
         this._startBtn = new MButtonF();
         this._startBtn.isScale9Grid = true;
         this._startBtn.text = CN.START_QUSET;
         this._startBtn.x = (_width - this._startBtn.width) / 2;
         this._startBtn.y = _height - this._startBtn.height - UIConfig.BORDER_GAP;
         addChild(this._startBtn);
         this._startBtn.addEventListener(MouseEvent.CLICK,this.startHandler,false,0,true);
      }
      
      private function getQuestString(param1:String) : String
      {
         var _loc2_:String = "";
         var _loc3_:String = "";
         var _loc4_:String = "";
         switch(param1)
         {
            case QuestInfoData.DAILY_QUEST:
               _loc3_ = "" + (this._quest.order < 10 ? "" + this._quest.order : this._quest.order);
               _loc4_ = "" + (this._quest.finishCount < 10 ? "" + this._quest.finishCount : this._quest.finishCount);
               _loc2_ = CN.replaceString(CN.DAILY_QUEST,_loc3_,this._quest.totalOrder,_loc4_);
               break;
            case QuestInfoData.WEEKLY_QUEST:
               _loc3_ = "" + (this._quest.order < 10 ? "" + this._quest.order : this._quest.order);
               _loc4_ = "" + (this._quest.finishCount < 10 ? "" + this._quest.finishCount : this._quest.finishCount);
               _loc2_ = CN.replaceString(CN.WEEKLY_QUEST,_loc3_,this._quest.totalOrder,_loc4_);
         }
         return _loc2_;
      }
      
      private function jiangDiNanDuHandler(param1:MouseEvent) : void
      {
         if(this._quest.difiiculty > 1)
         {
            QuestDataManager.getInstance().changeQuest(this._quest,false);
         }
         else
         {
            API.ui.addNotice(CN.REQUIRE_QUSET_MINIMUM);
         }
      }
      
      public function get quest() : BasicQuestInfoData
      {
         return this._quest;
      }
      
      private function tiShengHuiBaoHandler(param1:MouseEvent) : void
      {
         if(this._quest.richDegree < 10)
         {
            QuestDataManager.getInstance().changeQuest(this._quest,true);
         }
         else
         {
            API.ui.addNotice(CN.REQUIRE_QUSET_MAX);
         }
      }
      
      private function onDataCompelete(param1:Event) : void
      {
         var _loc9_:Object = null;
         var _loc10_:SimpleItemCell = null;
         var _loc11_:ItemData = null;
         if(param1)
         {
            this._quest.removeEventListener(QuestInfoData.DATA_COMPELETE,this.onDataCompelete);
         }
         this.destroy();
         this._descTextArea.htmlText = this.getQuestString(this._quest.questType);
         var _loc2_:String = CN.replaceString(CN.DIFFICULTY_QUSET,this._quest.difiiculty);
         _loc2_ += CN.replaceString(CN.REQUIRE_QUSET,this._quest.require);
         this._trackTextArea = new StructuredText(_loc2_,this._textSkin.width - UIConfig.BORDER_GAP * 2);
         this._trackTextArea.x = this._textSkin.x + UIConfig.BORDER_GAP;
         this._trackTextArea.y = this._textSkin.y + UIConfig.BORDER_GAP;
         addChildAt(this._trackTextArea,getChildIndex(this._textSkin) + 1);
         this._trackTextArea.filters = BaseUtil.getGlowFilter();
         var _loc3_:String = CN.replaceString(CN.RICHDEGREE_QUSET,this._quest.richDegree);
         _loc3_ += this._quest.simpleEncourge;
         this._encourgeTextArea.htmlText = _loc3_;
         this._cellContainer.y = this._encourgeTextArea.y + this._encourgeTextArea.height;
         var _loc4_:String = CN.replaceString(CN.ENCOURAGEX_QUSET,this._quest.encouragEx);
         this._teShuEncourge.htmlText = _loc4_;
         this._cellContainerEx.y = this._teShuEncourge.y + this._teShuEncourge.height;
         var _loc5_:Number = 10;
         var _loc6_:Number = 0;
         var _loc7_:int = int(this._quest.encourageItems.length);
         var _loc8_:int = 0;
         while(_loc8_ < _loc7_)
         {
            _loc9_ = this._quest.encourageItems[_loc8_];
            _loc10_ = new SimpleItemCell();
            _loc11_ = ItemFactory.createSingleItem(_loc9_.id);
            _loc11_.canTrade = false;
            _loc10_.itemData = _loc11_;
            _loc10_.label = _loc9_.count + "";
            _loc10_.x = _loc5_;
            _loc10_.y = _loc6_;
            this._cellContainer.addChild(_loc10_);
            _loc5_ += _loc10_.width + 5;
            if(_loc5_ > this._textSkin.width)
            {
               _loc5_ = 24;
               _loc6_ += _loc10_.height + 5;
            }
            _loc8_++;
         }
         _loc5_ = 6;
         _loc6_ = 0;
         _loc7_ = int(this._quest.encourageItemsEx.length);
         _loc8_ = 0;
         while(_loc8_ < _loc7_)
         {
            _loc9_ = this._quest.encourageItemsEx[_loc8_];
            _loc10_ = new SimpleItemCell();
            _loc11_ = ItemFactory.createSingleItem(_loc9_.id);
            _loc11_.canTrade = false;
            _loc10_.itemData = _loc11_;
            _loc10_.label = _loc9_.count + "";
            _loc10_.x = _loc5_;
            _loc10_.y = _loc6_;
            this._cellContainerEx.addChild(_loc10_);
            _loc5_ += _loc10_.width + 5;
            if(_loc5_ > this._textSkin.width)
            {
               _loc5_ = 24;
               _loc6_ += _loc10_.height + 5;
            }
            _loc8_++;
         }
      }
      
      public function destroy() : void
      {
         if(Boolean(this._trackTextArea) && Boolean(this._trackTextArea.parent))
         {
            removeChild(this._trackTextArea);
         }
         this._trackTextArea = null;
         while(this._cellContainer.numChildren > 0)
         {
            this._cellContainer.removeChildAt(0);
         }
         while(this._cellContainerEx.numChildren > 0)
         {
            this._cellContainerEx.removeChildAt(0);
         }
      }
   }
}

