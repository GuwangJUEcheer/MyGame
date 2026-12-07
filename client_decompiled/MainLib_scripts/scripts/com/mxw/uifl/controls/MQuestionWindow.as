package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MTabButton;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.itemRenderer.QuestionTreeItemRenderer;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.BasicQuestInfoData;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import com.yahoo.astra.fl.controls.Tree;
   import com.yahoo.astra.fl.controls.treeClasses.BranchNode;
   import com.yahoo.astra.fl.controls.treeClasses.LeafNode;
   import com.yahoo.astra.fl.controls.treeClasses.TNode;
   import com.yahoo.astra.fl.controls.treeClasses.TreeDataProvider;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class MQuestionWindow extends UIWindow
   {
      
      private static const WIDTH:Number = 524;
      
      private static const HEIGHT:Number = 396;
      
      private var _questBtn:MButton3;
      
      private var _checkBox:MCheckBox;
      
      private var guideTipPane:GuideTipPane;
      
      private var _selectedQuest:QuestInfoData;
      
      private var _promptTextField:TextField;
      
      private var _treeSkin:DisplayObject;
      
      private var _selectedItem:Object;
      
      private var _currentTreeData:Array;
      
      private var _questManager:QuestDataManager = QuestDataManager.getInstance();
      
      private var _waitBtn:MTabButton;
      
      public var infoPanel:MQuestionInfoPanel;
      
      private var _frontBackground:DisplayObject;
      
      private var _startBtn:MTabButton;
      
      private var _tree:Tree;
      
      public function MQuestionWindow()
      {
         startDragY = 30;
         super(WIDTH,HEIGHT);
      }
      
      private function hideDetailInfoPanel() : void
      {
         this.infoPanel.showContent(false);
         this._questBtn.visible = false;
         if(this._questManager.currentTree == QuestDataManager.TAB_ACCEPTED)
         {
            this._questManager.startSelectedItem = null;
         }
         else if(this._questManager.currentTree == QuestDataManager.TAB_NOT_ACCEPTED)
         {
            this._questManager.waitSelectedItem = null;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.__closeGuideTipPane();
         this.collectOpenNodes();
         super.onCloseBtnClick(param1);
         API.resetFocus();
      }
      
      public function showGuide(param1:int) : void
      {
         this.currentTree = QuestDataManager.TAB_ACCEPTED;
         this.updateTree();
         this.__closeGuideTipPane();
         if(this._selectedItem)
         {
            this.guideTipPane = new GuideTipPane();
            this.guideTipPane.mouseEnabled = false;
            this.guideTipPane.setDefaultTipData(param1,GuideTipPane.ARROW_DIRECTION_TOP);
            this.guideTipPane.x = 280;
            this.guideTipPane.y = 290;
            this.guideTipPane.addEventListener(GuideTipPaneEvent.CLOSE,this.__closeGuideTipPane);
            addChild(this.guideTipPane);
         }
      }
      
      private function collectOpenNodes() : void
      {
         var _loc4_:BranchNode = null;
         var _loc1_:Array = new Array();
         var _loc2_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < 6)
         {
            _loc4_ = this._tree.findNode("order",_loc3_ + "") as BranchNode;
            if((Boolean(_loc4_)) && _loc4_.isOpen())
            {
               _loc1_.push(_loc3_);
               _loc2_ = _loc4_.type;
            }
            _loc3_++;
         }
         this._questManager.openNodes[_loc2_] = _loc1_;
      }
      
      private function addToStageHandler(param1:Event) : void
      {
         this.setButtonState();
         this.updateTree();
      }
      
      private function treeItemClickHandler(param1:ListEvent) : void
      {
         var item:LeafNode = null;
         var e:ListEvent = param1;
         if(e.item is BranchNode)
         {
            if(BranchNode(e.item).isOpen())
            {
               item = LeafNode(BranchNode(e.item).children[0]);
               this.showLeafNode(item);
               this.setSelectedItem(item);
               CallaterManager.callater(function():void
               {
                  _tree.selectedItem = item;
               });
            }
            else
            {
               this.hideDetailInfoPanel();
            }
         }
         else if(e.item is LeafNode)
         {
            this.showLeafNode(LeafNode(e.item));
            this.setSelectedItem(LeafNode(e.item));
         }
         API.resetFocus();
      }
      
      public function updateTree() : void
      {
         if(this._questManager.currentTree == QuestDataManager.TAB_NOT_ACCEPTED)
         {
            this._selectedItem = this._questManager.waitSelectedItem;
            this.setTreeData(this._questManager.getPlaces(this._questManager.waitQuestions),this._questManager.waitQuestions);
         }
         else if(this._questManager.currentTree == QuestDataManager.TAB_ACCEPTED)
         {
            this._selectedItem = this._questManager.startSelectedItem;
            this.setTreeData(this._questManager.getPlaces(this._questManager.startQuestions),this._questManager.startQuestions);
         }
      }
      
      private function showLeafNode(param1:LeafNode) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         if(param1)
         {
            _loc2_ = int(param1.questId);
            _loc3_ = this._questManager.currentTree == QuestDataManager.TAB_NOT_ACCEPTED ? this._questManager.waitQuestions : this._questManager.startQuestions;
            this._selectedQuest = this._questManager.getQuestionById(_loc2_,_loc3_);
            this.showDetailInfoPanel(this._selectedQuest);
         }
      }
      
      override protected function createChildren() : void
      {
         title = CN.QUEST;
         this._frontBackground = new MYellow_background();
         addChild(this._frontBackground);
         this._frontBackground.x = UIConfig.BORDER_GAP;
         this._frontBackground.y = 36;
         this._frontBackground.width = WIDTH - UIConfig.BORDER_GAP * 2;
         this._frontBackground.height = HEIGHT - 69;
         this._treeSkin = new MPane_background();
         this._treeSkin.x = this._frontBackground.x + UIConfig.BORDER_GAP;
         this._treeSkin.width = 218;
         this._treeSkin.height = 296;
         addChild(this._treeSkin);
         this.infoPanel = new MQuestionInfoPanel(this._frontBackground.width - this._treeSkin.width - UIConfig.BORDER_GAP * 2 - 2,this._treeSkin.height);
         this.infoPanel.x = this._treeSkin.x + this._treeSkin.width + 2;
         addChild(this.infoPanel);
         this._startBtn = new MTabButtonF();
         this._startBtn.isScale9Grid = true;
         this._startBtn.addEventListener(MouseEvent.CLICK,this.selectedTabHandler,false,0,true);
         addChild(this._startBtn);
         this._waitBtn = new MTabButtonF();
         this._waitBtn.isScale9Grid = true;
         this._waitBtn.addEventListener(MouseEvent.CLICK,this.selectedTabHandler,false,0,true);
         addChild(this._waitBtn);
         this._waitBtn.text = CN.QUEST_UNACCEPT;
         this._startBtn.text = CN.QUEST_ACCEPTED;
         this._waitBtn.y = this._startBtn.y = this._frontBackground.y + UIConfig.BORDER_GAP;
         this._startBtn.x = 10;
         this._waitBtn.x = this._startBtn.x + this._startBtn.width + 1;
         this.infoPanel.y = this._treeSkin.y = this._waitBtn.y + this._waitBtn.height - 2;
         this._tree = new Tree();
         this._tree.width = this._treeSkin.width - 8;
         this._tree.height = this._treeSkin.height - 8;
         this._tree.x = this._treeSkin.x + 4;
         this._tree.y = this._treeSkin.y + 4;
         this._tree.rowHeight = 24;
         this._tree.setStyle("cellRenderer",QuestionTreeItemRenderer);
         this._tree.addEventListener(ListEvent.ITEM_CLICK,this.treeItemClickHandler,false,0,true);
         addChild(this._tree);
         this._questBtn = new MButtonF();
         this._questBtn.isScale9Grid = true;
         addChild(this._questBtn);
         this._questBtn.y = HEIGHT - this._questBtn.height - UIConfig.BORDER_GAP;
         this._questBtn.addEventListener(MouseEvent.CLICK,this.clickQuestBtnHandler,false,0,true);
         this._checkBox = new MCheckBoxF();
         this._checkBox.text = CN.QUEST_BTN_TRACK;
         addChild(this._checkBox);
         this._checkBox.selected = this._questManager.isShowQuestTrackWindow;
         this._checkBox.y = HEIGHT - this._checkBox.height - UIConfig.CONTENT_GAP;
         this._checkBox.x = UIConfig.BORDER_GAP;
         this._checkBox.addEventListener(MouseEvent.CLICK,this.__onTrackBtnClick,false,0,true);
         this._promptTextField = new TextField();
         this._promptTextField.width = this._frontBackground.width - UIConfig.CONTENT_GAP * 2;
         this._promptTextField.x = this._frontBackground.x + UIConfig.CONTENT_GAP;
         this._promptTextField.selectable = false;
         this._promptTextField.wordWrap = true;
         this._promptTextField.multiline = true;
         this._promptTextField.visible = false;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.bold = true;
         _loc1_.size = 14;
         _loc1_.align = "center";
         _loc1_.color = UIConfig.UI_BLUE;
         this._promptTextField.filters = BaseUtil.getGlowFilter();
         this._promptTextField.defaultTextFormat = _loc1_;
         addChild(this._promptTextField);
         addEventListener(Event.ADDED_TO_STAGE,this.addToStageHandler,false,0,true);
         addEventListener(Event.REMOVED_FROM_STAGE,this.removeToStageHandler,false,0,true);
         addEventListener(TextEvent.LINK,this.__onTextClick,false,0,true);
      }
      
      private function clickQuestBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         if(!this._selectedQuest)
         {
            return;
         }
         if(this._questManager.currentTree == QuestDataManager.TAB_ACCEPTED)
         {
            _loc2_ = CN.QUEST_TIP_GIVE_UP;
            if(this._selectedQuest.questType == QuestInfoData.DAILY_QUEST)
            {
               _loc2_ += CN.RIHUAN_HORTATION_MAX;
            }
            else if(this._selectedQuest.questType == QuestInfoData.WEEKLY_QUEST)
            {
               _loc2_ += CN.ZHOUHUAN_HORTATION_MAX;
            }
            else if(this._selectedQuest.questType == QuestInfoData.HUSONG_QUEST)
            {
               _loc2_ += LangUtil.get("HUSONG_HORTATION_MAX");
            }
            MDialog.showMessageDialog(_loc2_,stage,this.__giveUpQueest,true,MDialog.OK | MDialog.CANCEL);
         }
         else if(this._questManager.currentTree == QuestDataManager.TAB_NOT_ACCEPTED)
         {
            this.__closeGuideTipPane();
            API.characterHandler.MovePlayerToNpc(this._selectedQuest.npcId);
         }
      }
      
      private function removeToStageHandler(param1:Event) : void
      {
      }
      
      public function setData(param1:Array) : void
      {
         this._questManager.startQuestions = param1;
         if(this._questManager.currentTree == QuestDataManager.TAB_ACCEPTED)
         {
            this.updateTree();
         }
      }
      
      private function __giveUpQueest(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            if(this._selectedQuest.isLoopQuest())
            {
               API.ui.content.setDOShow(UIConfig.DAILY_QUEST_WINDOW,false);
            }
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,this._selectedQuest.questId);
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_FINISH_QUEST,this._selectedQuest.questId);
            API.client.requestForfeitQuest(this._selectedQuest.questId);
         }
      }
      
      private function updateQuestButton() : void
      {
         this._questBtn.visible = false;
         switch(this._questManager.currentTree)
         {
            case QuestDataManager.TAB_NOT_ACCEPTED:
               this._questBtn.enabled = true;
               this._questBtn.text = CN.QUEST_BTN_ACCEPT_QUEST;
               break;
            case QuestDataManager.TAB_ACCEPTED:
               this._questBtn.text = CN.QUEST_BTN_GIVE_UP;
               this._questBtn.visible = true;
               this._questBtn.enabled = QuestInfoData(this._selectedQuest).isQuitable();
         }
         this._questBtn.x = WIDTH - this._questBtn.width - UIConfig.BORDER_GAP;
      }
      
      public function handData(param1:QuestInfoData, param2:String) : void
      {
         if(Boolean(this._questManager.startSelectedItem) && param1.questId == this._questManager.startSelectedItem.questId)
         {
            this._questManager.startSelectedItem = null;
         }
         if(this._questManager.currentTree == QuestDataManager.TAB_ACCEPTED)
         {
            this.updateTree();
         }
      }
      
      public function setUnacceptData(param1:Array) : void
      {
         this._questManager.waitQuestions = param1;
         if(this._questManager.currentTree == QuestDataManager.TAB_NOT_ACCEPTED)
         {
            this.updateTree();
         }
      }
      
      private function setButtonState() : void
      {
         this._waitBtn.enabled = this._questManager.currentTree != QuestDataManager.TAB_NOT_ACCEPTED;
         this._startBtn.enabled = this._questManager.currentTree != QuestDataManager.TAB_ACCEPTED;
         this._questBtn.visible = this._questManager.currentTree == QuestDataManager.TAB_ACCEPTED;
      }
      
      public function setTrackBtnState(param1:Boolean) : void
      {
         this._checkBox.selected = param1;
      }
      
      private function __closeGuideTipPane(param1:GuideTipPaneEvent = null) : void
      {
         if(Boolean(this.guideTipPane) && contains(this.guideTipPane))
         {
            removeChild(this.guideTipPane);
         }
         this.guideTipPane = null;
      }
      
      public function updateCurrentQuest(param1:QuestInfoData) : void
      {
         var _loc3_:int = 0;
         if(!param1)
         {
            return;
         }
         if(Boolean(this._selectedQuest) && this._selectedQuest.questId == param1.questId)
         {
            this._selectedQuest = param1;
            this.infoPanel.setQuestion(this._selectedQuest,this._questManager.currentTree);
         }
         var _loc2_:TNode = this._tree.findNode("questId",param1.questId + "");
         if(_loc2_)
         {
            _loc2_.label = this._questManager.getQuestNameString(param1);
            _loc3_ = this._tree.selectedIndex;
            this._tree.selectedIndex = -1;
            this._tree.selectedIndex = _loc3_;
         }
      }
      
      public function giveUpData(param1:QuestInfoData) : void
      {
         if(Boolean(this._questManager.startSelectedItem) && param1.questId == this._questManager.startSelectedItem.questId)
         {
            this._selectedItem = this._questManager.startSelectedItem = null;
         }
         this.updateTree();
      }
      
      private function setSelectedItem(param1:TNode) : void
      {
         this._selectedItem = param1;
         if(this._questManager.currentTree == QuestDataManager.TAB_NOT_ACCEPTED)
         {
            this._questManager.waitSelectedItem = this._selectedItem;
         }
         else if(this._questManager.currentTree == QuestDataManager.TAB_ACCEPTED)
         {
            this._questManager.startSelectedItem = this._selectedItem;
         }
      }
      
      public function acceptData(param1:int, param2:BasicQuestInfoData) : void
      {
         this._questManager.startSelectedItem = param2;
         this._questManager.waitSelectedItem = null;
         this.updateTree();
      }
      
      private function __onTextClick(param1:TextEvent) : void
      {
         if(param1.text.indexOf("npc") != -1)
         {
            this.__closeGuideTipPane();
         }
      }
      
      private function setTreeData(param1:Array, param2:Array) : void
      {
         if(this._questManager.loadQuests.length > 0)
         {
            return;
         }
         CallaterManager.callater(this.drawTreeNow,[param1,param2]);
      }
      
      public function showDailyQuestView(param1:QuestInfoData) : void
      {
         this._selectedQuest = param1;
         this._questManager.startSelectedItem = this._selectedQuest;
         if(this._questManager.currentTree != QuestDataManager.TAB_ACCEPTED)
         {
            this.currentTree = QuestDataManager.TAB_ACCEPTED;
            this.updateTree();
         }
         else
         {
            this._selectedItem = this._tree.exposeNode("questId",this._selectedQuest.questId + "");
            this._tree.selectedItem = this._selectedItem;
            this.showDetailInfoPanel(this._selectedQuest);
         }
      }
      
      public function set currentTree(param1:int) : void
      {
         if(this._questManager.currentTree != param1)
         {
            this._questManager.currentTree = param1;
            this.setButtonState();
         }
      }
      
      private function showDetailInfoPanel(param1:QuestInfoData) : void
      {
         this.updateQuestButton();
         this.infoPanel.setQuestion(param1,this._questManager.currentTree);
      }
      
      private function drawTreeNow(param1:Array) : void
      {
         var _loc4_:XML = null;
         var _loc5_:Object = null;
         var _loc6_:TreeDataProvider = null;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:String = null;
         var _loc10_:XML = null;
         var _loc11_:Object = null;
         var _loc12_:TNode = null;
         var _loc2_:Array = param1[0];
         var _loc3_:Array = param1[1];
         if(Boolean(_loc3_) && _loc3_.length > 0)
         {
            this._promptTextField.visible = false;
            _loc3_.sortOn("requestLevel");
            this._currentTreeData = _loc3_;
            this.collectOpenNodes();
            _loc4_ = <root></root>;
            for each(_loc5_ in _loc2_)
            {
               _loc9_ = _loc5_.name + "（" + _loc5_.count + "）";
               _loc10_ = <categoryNode label={_loc9_} order={_loc5_.order} type={this._questManager.currentTree}/>;
               for each(_loc11_ in _loc3_)
               {
                  if(_loc11_.category.order == _loc5_.order)
                  {
                     _loc10_.appendChild(this._questManager.transferQuestionInfoToXML(_loc11_ as QuestInfoData));
                  }
               }
               _loc4_.appendChild(_loc10_);
            }
            _loc6_ = new TreeDataProvider(_loc4_);
            this._tree.dataProvider = _loc6_;
            _loc7_ = this._questManager.openNodes[this._questManager.currentTree + ""] ? this._questManager.openNodes[this._questManager.currentTree + ""] : [];
            _loc8_ = 0;
            while(_loc8_ < _loc7_.length)
            {
               _loc12_ = this._tree.findNode("order",_loc7_[_loc8_] + "") as BranchNode;
               if(_loc12_)
               {
                  _loc12_.openNode();
               }
               _loc8_++;
            }
            if(Boolean(this._selectedItem) && (Boolean(this._selectedItem = this._tree.findNode("questId",this._selectedItem.questId))))
            {
               if(!TNode(this._selectedItem).parentNode.isOpen())
               {
                  TNode(this._selectedItem).parentNode.openNode();
               }
               this._tree.selectedItem = this._selectedItem;
               this.setSelectedItem(this._tree.selectedItem as TNode);
            }
            else
            {
               this._tree.selectedIndex = 0;
               if(Boolean(this._tree.selectedItem) && this._tree.selectedItem is BranchNode)
               {
                  BranchNode(this._tree.selectedItem).openNode();
                  this._tree.selectedIndex = 1;
               }
               this.setSelectedItem(this._tree.selectedItem as TNode);
            }
            this.showLeafNode(LeafNode(this._selectedItem));
         }
         else
         {
            this._tree.dataProvider = new DataProvider();
            this._selectedQuest = null;
            this.hideDetailInfoPanel();
            this._promptTextField.visible = true;
            if(this._questManager.currentTree == QuestDataManager.TAB_NOT_ACCEPTED)
            {
               this._promptTextField.text = CN.QUEST_UNACCEPT_QUEST_PROMPT;
            }
            else if(this._questManager.currentTree == QuestDataManager.TAB_ACCEPTED)
            {
               this.__closeGuideTipPane();
               this._promptTextField.text = CN.QUEST_ACCEPTED_QUEST_PROMPT;
            }
            this._promptTextField.y = (this._tree.height - this._promptTextField.textHeight - 6) / 2 + this._tree.y;
         }
      }
      
      private function selectedTabHandler(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         if(_loc2_ == this._waitBtn)
         {
            this.currentTree = QuestDataManager.TAB_NOT_ACCEPTED;
            QuestDataManager.getInstance().getWaitQuestions();
         }
         else if(_loc2_ == this._startBtn)
         {
            this.currentTree = QuestDataManager.TAB_ACCEPTED;
         }
         this.updateTree();
      }
      
      private function __onTrackBtnClick(param1:Event) : void
      {
         this._questManager.isShowQuestTrackWindow = this._checkBox.selected;
         API.ui.content.setDOShow2(API.ui.content.questTrackerWindow,this._checkBox.selected);
         if(API.ui.content.systemConfigWindow)
         {
            API.ui.content.systemConfigWindow.setHideQuestTrackerWindowCheckBox(!this._checkBox.selected);
         }
      }
   }
}

