package com.mxw.uifl.controls.guwan
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.itemRenderer.QuestionTreeItemRenderer;
   import com.mxw.uifl.events.GuwanshoujiWindowEvent;
   import com.yahoo.astra.fl.controls.Tree;
   import com.yahoo.astra.fl.controls.treeClasses.BranchNode;
   import com.yahoo.astra.fl.controls.treeClasses.LeafNode;
   import com.yahoo.astra.fl.controls.treeClasses.TNode;
   import com.yahoo.astra.fl.controls.treeClasses.TreeDataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.utils.Dictionary;
   
   public class GuwanshoujiWindow extends MWindow
   {
      
      private var tf3:TextField;
      
      private var _gained:Boolean;
      
      private var _tree:Tree;
      
      private var _saveTreeItemDateDy:Dictionary;
      
      private var curNodeId:int;
      
      private var curLevel:int;
      
      private var _tiJiaoShuoMing:DisplayObject;
      
      private var _keShouJiWuPin:DisplayObject;
      
      private var _selectedItem:Object;
      
      private var _finish:Boolean;
      
      public var background2:Sprite;
      
      public var background3:Sprite;
      
      public var background4:Sprite;
      
      private var cardLevel:Object;
      
      private var btn1:MButton3;
      
      private var btn2:MButton3;
      
      private var cardData:Object;
      
      private var isInit:Boolean = true;
      
      public var infoPanel:GuwanshoujiInfoPanel;
      
      private var _saveTreeItemIdDy:Dictionary;
      
      public function GuwanshoujiWindow()
      {
         super();
         this.init();
      }
      
      private function init() : void
      {
         this.newBackgruond();
         this._keShouJiWuPin = BaseUtil.getLabel2(LangUtilUI.get("UI_34"),80);
         this._keShouJiWuPin.x = 70;
         this._keShouJiWuPin.y = 46;
         addChild(this._keShouJiWuPin);
         this._tiJiaoShuoMing = BaseUtil.getLabel2(LangUtilUI.get("UI_58"),56);
         this._tiJiaoShuoMing.x = 70;
         this._tiJiaoShuoMing.y = 274;
         addChild(this._tiJiaoShuoMing);
         this.infoPanel = new GuwanshoujiInfoPanel();
         this.infoPanel.x = 192;
         this.infoPanel.y = 50;
         addChild(this.infoPanel);
         this.btn1 = new MButtonF();
         this.btn1.x = 442;
         this.btn1.y = 312;
         this.btn1.width = UIConfig.btn_width_four;
         this.btn1.text = "一键提交";
         this.btn1.isDelay = true;
         addChild(this.btn1);
         MToolTipText.createToolTip(PopUpMananger.stage,this.btn1,CN.GUWAN_SHOUJI_REFER_KAPIAN_BTN_TIP);
         this.btn2 = new MButtonF();
         this.btn2.x = this.btn1.x;
         this.btn2.y = 337;
         this.btn2.width = UIConfig.btn_width_four;
         this.btn2.text = CN.GUWAN_SHOUJI_LINGQU_AWARD;
         this.btn2.isDelay = true;
         this.btn2.isScale9Grid = this.btn1.isScale9Grid = false;
         addChild(this.btn2);
         this.btn1.addEventListener(MouseEvent.CLICK,this.onClickBtn1);
         this.btn2.addEventListener(MouseEvent.CLICK,this.onClickBtn2);
         var _loc1_:Box = new Box();
         _loc1_.x = 23;
         _loc1_.y = 300;
         _loc1_.setSize(155,72);
         addChild(_loc1_);
         this.tf3 = new TextField();
         this.tf3.width = 155;
         this.tf3.wordWrap = this.tf3.multiline = true;
         this.tf3.htmlText = CN.GUWAN_SHOUJI_REFER_KAPIAN_SAY;
         this.tf3.height = this.tf3.textHeight + 6;
         this.tf3.filters = BaseUtil.getGlowFilter();
         this.tf3.mouseEnabled = false;
         _loc1_.addContentChild(this.tf3);
         this._tree = new Tree();
         this._tree.width = 171;
         this._tree.height = 200;
         this._tree.x = 13;
         this._tree.y = 65;
         this._tree.rowHeight = 24;
         this._tree.setStyle("cellRenderer",QuestionTreeItemRenderer);
         this._tree.addEventListener(ListEvent.ITEM_CLICK,this.treeItemClickHandler,false,0,true);
         addChild(this._tree);
         this.cardLevel = StringTool.getAllCardObjLevel();
         this.curLevel = this.cardLevel[0];
         this.curNodeId = 0;
         this._saveTreeItemDateDy = new Dictionary();
      }
      
      private function treeItemClickHandler(param1:ListEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         this._selectedItem = param1.item;
         if(param1.item is BranchNode)
         {
            this.infoPanel.destory();
            this.btn1.enabled = this.btn2.enabled = false;
            if(!BranchNode(param1.item).isOpen())
            {
               BranchNode(param1.item).closeNode();
               return;
            }
            this.curLevel = param1.item.id;
            if(this._saveTreeItemIdDy[this.curLevel] == true)
            {
               this._saveTreeItemIdDy[this.curLevel] = false;
               this.requestCard_getLevelInfo();
            }
         }
         else if(param1.item is LeafNode)
         {
            _loc2_ = param1.item.id;
            _loc3_ = _loc2_.split("_");
            this.curLevel = _loc3_[0];
            this.curNodeId = _loc3_[1];
            if(this._saveTreeItemIdDy[this.curLevel + "_" + this.curNodeId] == true)
            {
               this._saveTreeItemIdDy[this.curLevel + "_" + this.curNodeId] = false;
               this.requestCard_getNodeInfo();
            }
            else
            {
               this._finish = param1.item.finish;
               this._gained = param1.item.gained;
               this.setBtnEnabled();
               this.infoPanel.setNodeData(this.curLevel,this.curNodeId,param1.item.finish,this._saveTreeItemDateDy[this.curLevel + "_" + this.curNodeId]);
            }
         }
      }
      
      public function requestCard_getLevelInfo() : void
      {
         var _loc1_:GuwanshoujiWindowEvent = new GuwanshoujiWindowEvent(GuwanshoujiWindowEvent.LEVELINFO);
         _loc1_.level = this.curLevel;
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function newBackgruond() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         background = new MWindow_background();
         background.width = 534;
         background.height = 384;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         title = CN.GUWAN_SHOUJI_WINDOW_TITLE;
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = 340;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 12;
         this.background3.y = 64;
         this.background3.width = 178;
         this.background3.height = 208;
         addChild(this.background3);
         this.background3 = new MPane_background();
         this.background3.x = 12;
         this.background3.y = 290;
         this.background3.width = 178;
         this.background3.height = 83;
         addChild(this.background3);
         _loc1_ = new UISwfMovieClipAgent("UISwf_CharAttributeIcon_left",true).mcIgnoreLoading;
         _loc1_.x = 20;
         _loc1_.y = 44;
         addChild(_loc1_);
         _loc2_ = new UISwfMovieClipAgent("UISwf_CharAttributeIcon_right",true).mcIgnoreLoading;
         _loc2_.x = 153;
         _loc2_.y = 44;
         addChild(_loc2_);
         _loc3_ = new UISwfMovieClipAgent("UISwf_CharAttributeIcon_left",true).mcIgnoreLoading;
         _loc3_.x = 20;
         _loc3_.y = 275;
         addChild(_loc3_);
         _loc4_ = new UISwfMovieClipAgent("UISwf_CharAttributeIcon_right",true).mcIgnoreLoading;
         _loc4_.x = 153;
         _loc4_.y = 275;
         addChild(_loc4_);
      }
      
      public function onCard_NodeInfo(param1:int, param2:int, param3:Boolean, param4:Boolean, param5:Array) : void
      {
         this.infoPanel.setNodeData(param1,param2,param3,param5);
         this._saveTreeItemDateDy[param1 + "_" + param2] = param5;
         this._finish = param3;
         if(param3)
         {
            this.updateNodeState(param1,param2,param3,param4);
         }
         this._gained = param4;
         this.setBtnEnabled();
      }
      
      public function onCard_levelInfo(param1:int, param2:Array) : void
      {
         this.updataTreeData(param1,param2);
      }
      
      private function setBtnEnabled() : void
      {
         if(this._finish && !this._gained)
         {
            this.btn2.enabled = true;
         }
         else
         {
            this.btn2.enabled = false;
         }
         this.btn1.enabled = true;
      }
      
      public function requestCard_getNodeInfo() : void
      {
         var _loc1_:GuwanshoujiWindowEvent = new GuwanshoujiWindowEvent(GuwanshoujiWindowEvent.NODEINFO);
         _loc1_.level = this.curLevel;
         _loc1_.node = this.curNodeId;
         EventManager.dispatchEvent(_loc1_);
      }
      
      public function updataTreeData(param1:int, param2:Array) : void
      {
         var _loc5_:String = null;
         var _loc6_:TNode = null;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            _loc5_ = param1 + "_" + param2[_loc3_].nodeId;
            _loc6_ = this._tree.findNode("id",_loc5_);
            if(_loc6_)
            {
               _loc7_ = String(_loc6_.label).lastIndexOf("(");
               _loc8_ = String(_loc6_.label).slice(0,_loc7_);
               _loc6_.finish = param2[_loc3_].finish;
               if(param2[_loc3_].finish)
               {
                  _loc6_.label = CN.replaceString(CN.GUWAN_SHOUJI_YIWAN_CHENG,_loc8_);
               }
               else
               {
                  _loc6_.label = CN.replaceString(CN.GUWAN_SHOUJI_WEIWAN_CHENG,_loc8_);
               }
            }
            _loc3_++;
         }
         var _loc4_:Object = this._tree.selectedItem;
         this._tree.selectedIndex = -1;
         this._tree.selectedItem = _loc4_;
      }
      
      private function onClickBtn1(param1:MouseEvent) : void
      {
         var _loc2_:GuwanshoujiWindowEvent = new GuwanshoujiWindowEvent(GuwanshoujiWindowEvent.COMMITITEM);
         _loc2_.level = this.curLevel;
         _loc2_.node = this.curNodeId;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function onClickBtn2(param1:MouseEvent) : void
      {
         var _loc2_:GuwanshoujiWindowEvent = new GuwanshoujiWindowEvent(GuwanshoujiWindowEvent.GAIN);
         _loc2_.level = this.curLevel;
         _loc2_.node = this.curNodeId;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function updateNodeState(param1:int, param2:int, param3:Boolean, param4:Boolean) : void
      {
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc9_:Object = null;
         var _loc5_:String = param1 + "_" + param2;
         var _loc6_:TNode = this._tree.findNode("id",_loc5_);
         if(_loc6_)
         {
            _loc7_ = String(_loc6_.label).lastIndexOf("(");
            _loc8_ = String(_loc6_.label).slice(0,_loc7_);
            _loc6_.finish = param3;
            _loc6_.gained = param4;
            if(param3)
            {
               _loc6_.label = CN.replaceString(CN.GUWAN_SHOUJI_YIWAN_CHENG,_loc8_);
            }
            _loc9_ = this._tree.selectedItem;
            this._tree.selectedIndex = -1;
            this._tree.selectedItem = _loc9_;
         }
      }
      
      public function setTreeData() : void
      {
         var _loc1_:XML = null;
         var _loc2_:Object = null;
         var _loc3_:TreeDataProvider = null;
         var _loc4_:String = null;
         var _loc5_:XML = null;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:XML = null;
         if(this.isInit)
         {
            _loc1_ = <root></root>;
            this._saveTreeItemIdDy = new Dictionary();
            for each(_loc2_ in this.cardLevel)
            {
               this.cardData = StringTool.getCardObjFromLevel(int(_loc2_));
               _loc4_ = _loc2_ + CN.GUWAN_SHOUJI_SHOUJI;
               _loc5_ = <categoryNode label={_loc4_} id={_loc2_}/>;
               for(_loc6_ in this.cardData)
               {
                  _loc7_ = CN.replaceString(CN.GUWAN_SHOUJI_WEIWAN_CHENG,this.cardData[_loc6_].name);
                  _loc8_ = <q label={_loc7_} id={_loc2_ + "_" + _loc6_} finish={false} gained={false}/>;
                  _loc5_.appendChild(_loc8_);
                  this._saveTreeItemIdDy[_loc2_ + "_" + _loc6_] = true;
               }
               _loc1_.appendChild(_loc5_);
               this._saveTreeItemIdDy[_loc2_] = true;
            }
            _loc3_ = new TreeDataProvider(_loc1_);
            this._tree.dataProvider = _loc3_;
            this.isInit = false;
            this._tree.selectedIndex = 0;
            if(Boolean(this._tree.selectedItem) && this._tree.selectedItem is BranchNode)
            {
               BranchNode(this._tree.selectedItem).openNode();
               this._tree.selectedIndex = 1;
            }
            this.requestCard_getLevelInfo();
            this.requestCard_getNodeInfo();
         }
      }
   }
}

