package com.mxw.uifl.controls.kunChong
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.MessageTipPane2;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   
   public class KunChongPanel extends MUIComponent
   {
      
      private var _kunChongItems:Array;
      
      private var _equipPanel:Sprite;
      
      private var _propField:TextArea2;
      
      private var _titleLabel:MLabel;
      
      private var _strengthBtn:MButton3;
      
      private var _isMyself:Boolean;
      
      private var _equips:Dictionary;
      
      private var _strengthDescField:TextArea2;
      
      private var _descField:TextArea2;
      
      private var _introDuceBtn:MLabel;
      
      public function KunChongPanel(param1:Boolean)
      {
         this._isMyself = param1;
         super();
      }
      
      public function hideView() : void
      {
      }
      
      private function showIntroduceHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.KUNCHONG_INTRODUCE_WINDOW);
      }
      
      private function removeProxy() : void
      {
         DragManager.getInstance().removeDragDataProxy();
      }
      
      private function updatePropDesc() : void
      {
         var _loc5_:String = null;
         var _loc6_:EqpData = null;
         var _loc1_:Dictionary = new Dictionary(true);
         var _loc2_:int = this._kunChongItems ? int(this._kunChongItems.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc6_ = this._kunChongItems[_loc3_];
            if(_loc1_[_loc6_.baseAttrType])
            {
               _loc1_[_loc6_.baseAttrType] += _loc6_.baseAttrValue;
               _loc1_[_loc6_.baseAttrType] += _loc6_.strengthValue;
            }
            else
            {
               _loc1_[_loc6_.baseAttrType] = _loc6_.baseAttrValue;
               _loc1_[_loc6_.baseAttrType] += _loc6_.strengthValue;
            }
            _loc3_++;
         }
         var _loc4_:String = "";
         for(_loc5_ in _loc1_)
         {
            _loc4_ += ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(int(_loc5_))] + " +" + _loc1_[_loc5_] + "\r";
         }
         if(_loc4_)
         {
            this._propField.htmlText = LangUtil.get("KUNCHONG_PANEL_PROP_DESC2") + _loc4_ + "\r" + LangUtil.get("KUNCHONG_PANEL_PROP_DESC");
         }
         else
         {
            this._propField.htmlText = LangUtil.get("KUNCHONG_PANEL_PROP_DESC");
         }
      }
      
      public function updateView(param1:Array) : void
      {
         this._kunChongItems = param1;
         var _loc2_:int = this._kunChongItems ? int(this._kunChongItems.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            KunChongCell(this._equips[this._kunChongItems[_loc3_].position]).itemData = this._kunChongItems[_loc3_];
            _loc3_++;
         }
         this.updatePropDesc();
      }
      
      private function createEquipPanel() : void
      {
         this._equips = new Dictionary(true);
         var _loc1_:MovieClip = new UISwfMovieClipAgent("UISwf_KunChongUI_BgSkin",true).mcIgnoreLoading;
         this._equipPanel.addChild(_loc1_);
         this._equips[EquipmentPosition.KunChongA] = this.createCell(-4,14,EquipmentPosition.KunChongA);
         this._equips[EquipmentPosition.KunChongB] = this.createCell(169,14,EquipmentPosition.KunChongB);
         this._equips[EquipmentPosition.KunChongC] = this.createCell(169,150,EquipmentPosition.KunChongC);
         this._equips[EquipmentPosition.KunChongD] = this.createCell(-4,150,EquipmentPosition.KunChongD);
      }
      
      private function kunChongStrengthHandler(param1:MouseEvent) : void
      {
         KunChongManager.getInstance().showStrengthView(null);
      }
      
      private function clickCellHandler(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc2_:KunChongCell = param1.currentTarget as KunChongCell;
         if(Boolean(_loc2_.itemData) && DragManager.getInstance().dragData == null)
         {
            _loc3_ = int(API.dataCenter.getBagEmptyPositionById(_loc2_.itemData.id));
            if(_loc3_ > 0)
            {
               API.client.requestUnequipItem(_loc2_.itemData.position,_loc3_);
            }
            else
            {
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
            }
         }
      }
      
      private function cellMouseUpHandler(param1:MouseEvent) : void
      {
         var _loc2_:KunChongCell = param1.currentTarget as KunChongCell;
         var _loc3_:DragManager = DragManager.getInstance();
         if(Boolean(_loc3_.dragData) && _loc3_.dragSource == DragManager.ITEM_WINDOW)
         {
            if(ItemType.isItemAKunChong(ItemData(_loc3_.dragData).id))
            {
               API.client.requestMoveItem(_loc3_.dragData.category,_loc3_.dragData.position,_loc2_.position);
            }
            CallaterManager.callater(this.removeProxy);
         }
      }
      
      public function onUpdateKunChong(param1:ItemData) : void
      {
         this._kunChongItems = KunChongManager.getInstance().kunChongItems;
         KunChongCell(this._equips[param1.position]).itemData = param1 as EqpData;
         this.updatePropDesc();
      }
      
      public function onRemoveKunChong(param1:int) : void
      {
         this._kunChongItems = KunChongManager.getInstance().kunChongItems;
         KunChongCell(this._equips[param1]).itemData = null;
         this.updatePropDesc();
      }
      
      override protected function createChildren() : void
      {
         setSize(421,367);
         setSkin(MPane_background);
         this._titleLabel = BaseUtil.getLabel(LangUtil.get("KUNCHONG_TITLE"),UIConfig.UI_GREEN);
         this._titleLabel.adjustContent = false;
         this._titleLabel.align = "center";
         this._titleLabel.width = 194;
         this._titleLabel.x = UIConfig.CONTENT_GAP;
         this._titleLabel.y = 4;
         addChild(this._titleLabel);
         this._descField = new TextArea2();
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.setSize(this._titleLabel.width,75);
         this._descField.hasGlow = true;
         this._descField.setPosition(this._titleLabel.x,this._titleLabel.y + 18);
         this._descField.htmlText = LangUtil.get("KUNCHONG_PANEL_DESC");
         addChild(this._descField);
         this._strengthDescField = new TextArea2();
         this._strengthDescField.paddingH = this._strengthDescField.paddingV = 0;
         this._strengthDescField.hasGlow = true;
         this._strengthDescField.setSize(192,40);
         this._strengthDescField.setPosition(this._descField.x + this._descField.width + 20,this._descField.y);
         this._strengthDescField.htmlText = LangUtil.get("KUNCHONG_PANEL_STRENGTH_DESC");
         addChild(this._strengthDescField);
         this._strengthBtn = new MButtonF();
         this._strengthBtn.width = UIConfig.btn_width_four;
         this._strengthBtn.text = LangUtil.get("KUNCHONG_STRENGTH_BUTTON_NAME");
         this._strengthBtn.x = this._strengthDescField.x + (this._strengthDescField.width - this._strengthBtn.width) / 2;
         this._strengthBtn.y = this._strengthDescField.y + this._strengthDescField.height;
         addChild(this._strengthBtn);
         this._strengthBtn.addEventListener(MouseEvent.CLICK,this.kunChongStrengthHandler);
         this._equipPanel = new Sprite();
         this._equipPanel.x = this._titleLabel.x + 16;
         this._equipPanel.y = this._descField.y + this._descField.height + 8;
         addChild(this._equipPanel);
         this._propField = new TextArea2();
         this._propField.hasGlow = true;
         this._propField.width = 135;
         this._propField.height = 220;
         this._propField.x = this._equipPanel.x + 256;
         this._propField.y = this._equipPanel.y;
         this._propField.setSkin(MPane_background);
         addChild(this._propField);
         this._introDuceBtn = BaseUtil.getLabel(LangUtil.get("KUNCHONG_LEIBIE_JIESHAO"),UIConfig.UI_YELLOW);
         this._introDuceBtn.x = _width - this._introDuceBtn.width - UIConfig.CONTENT_GAP;
         this._introDuceBtn.y = this._propField.y + this._propField.height + UIConfig.CONTENT_GAP;
         addChild(this._introDuceBtn);
         this._introDuceBtn.buttonMode = this._introDuceBtn.useHandCursor = true;
         this._introDuceBtn.addEventListener(MouseEvent.CLICK,this.showIntroduceHandler);
         this.createEquipPanel();
      }
      
      private function createCell(param1:Number, param2:Number, param3:int) : KunChongCell
      {
         var _loc4_:KunChongCell = null;
         _loc4_ = new KunChongCell();
         _loc4_.position = param3;
         _loc4_.x = param1;
         _loc4_.y = param2;
         this._equipPanel.addChild(_loc4_);
         if(this._isMyself)
         {
            _loc4_.addEventListener(MouseEvent.CLICK,this.clickCellHandler,false,0,true);
            _loc4_.addEventListener(MouseEvent.MOUSE_UP,this.cellMouseUpHandler,false,0,true);
         }
         return _loc4_;
      }
   }
}

