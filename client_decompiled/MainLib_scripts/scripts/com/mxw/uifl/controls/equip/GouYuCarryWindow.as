package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.items.StoneData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.HBox;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class GouYuCarryWindow extends UIWindow
   {
      
      private var _stoneBox1:SimpleItemCell;
      
      private var _stoneBox2:SimpleItemCell;
      
      private var _stoneBox3:SimpleItemCell;
      
      private var _stoneBox4:SimpleItemCell;
      
      private var _stoneBox5:SimpleItemCell;
      
      private var _stoneBox6:SimpleItemCell;
      
      private var _eqtData:EqpData;
      
      private var _textField:TextArea2;
      
      private var _contentBox:MUIComponent;
      
      private var _descTextField:TextArea2;
      
      private var _stonePanel:HBox;
      
      public function GouYuCarryWindow()
      {
         super(300,204);
         dats = [ImgType.BaoShi];
      }
      
      override protected function onDatReady() : void
      {
         this.setData(this._eqtData);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._contentBox = new MUIComponent();
         this._contentBox.setPosition(UIConfig.BORDER_GAP,33);
         this._contentBox.setSize(_width - UIConfig.BORDER_GAP * 2,_height - UIConfig.BORDER_GAP - this._contentBox.y);
         addChild(this._contentBox);
         this._contentBox.setSkin(MYellow_background);
         this._descTextField = new TextArea2();
         this._descTextField.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descTextField.width = this._contentBox.width - UIConfig.CONTENT_GAP * 2;
         this._descTextField.height = 42;
         this._descTextField.hasGlow = true;
         this._contentBox.addChild(this._descTextField);
         this._stonePanel = new HBox();
         this._stonePanel.setPosition(UIConfig.CONTENT_GAP,this._descTextField.y + this._descTextField.height);
         this._stonePanel.setSize(this._descTextField.width,60);
         this._stonePanel.verticalAlign = this._stonePanel.horizontalAlign = true;
         this._stonePanel.setSkin(MPane_background);
         this._stonePanel.horizontalGap = 2;
         this._contentBox.addChild(this._stonePanel);
         this._stoneBox1 = new SimpleItemCell();
         this._stonePanel.addContentChild(this._stoneBox1);
         this._stoneBox2 = new SimpleItemCell();
         this._stonePanel.addContentChild(this._stoneBox2);
         this._stoneBox3 = new SimpleItemCell();
         this._stonePanel.addContentChild(this._stoneBox3);
         this._stoneBox4 = new SimpleItemCell();
         this._stonePanel.addContentChild(this._stoneBox4);
         this._stoneBox5 = new SimpleItemCell();
         this._stonePanel.addContentChild(this._stoneBox5);
         this._stoneBox6 = new SimpleItemCell();
         this._stonePanel.addContentChild(this._stoneBox6);
         this._stoneBox1.countLabel.visible = false;
         this._stoneBox2.countLabel.visible = false;
         this._stoneBox3.countLabel.visible = false;
         this._stoneBox4.countLabel.visible = false;
         this._stoneBox5.countLabel.visible = false;
         this._stoneBox6.countLabel.visible = false;
         this._stoneBox1.position = 0;
         this._stoneBox2.position = 1;
         this._stoneBox3.position = 2;
         this._stoneBox4.position = 3;
         this._stoneBox5.position = 4;
         this._stoneBox6.position = 5;
         this._textField = new TextArea2();
         this._textField.verticalAlign = true;
         this._textField.hasGlow = true;
         this._textField.setSize(this._descTextField.width,42);
         this._textField.setPosition(UIConfig.CONTENT_GAP,this._stonePanel.y + this._stonePanel.height + 4);
         var _loc1_:TextFormat = this._textField.textFormat;
         _loc1_.leading = 4;
         _loc1_.align = "center";
         this._textField.textFormat = _loc1_;
         this._contentBox.addChild(this._textField);
         this.initView();
         this._stonePanel.invalidateLayout();
      }
      
      public function handlerReslut(param1:int, param2:Array) : void
      {
         if(Boolean(this._eqtData) && param1 == this._eqtData.position)
         {
            EqpData(this._eqtData).inlayList = param2;
            this.setData(this._eqtData);
         }
      }
      
      private function getInalyCount() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,["special","inlay","stage" + this._eqtData.stage]);
         return _loc1_ ? int(_loc1_.count) : 0;
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:ItemData = null;
         this._eqtData = param1 as EqpData;
         if(!isDatReady())
         {
            return;
         }
         if(this._eqtData is EqpData)
         {
            _loc2_ = [this._stoneBox1,this._stoneBox2,this._stoneBox3,this._stoneBox4,this._stoneBox5,this._stoneBox6];
            if(ItemFactory.isItemAYuLian(this._eqtData.id))
            {
               title = CN.replaceString(CN.EQUIP_STONE_CARRY_WINDOW_TITLE,CN.EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES[1]);
               this._descTextField.htmlText = CN.replaceString(CN.EQUIP_STONE_CARRY_DESCS[0],CN.EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES[1]);
               this._textField.htmlText = CN.replaceString(CN.EQUIP_STONE_CARRY_DESCS[1],CN.EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES[1]);
               _loc6_ = _loc5_ = this.getInalyCount();
               while(_loc6_ < 6)
               {
                  _loc2_[_loc6_].visible = false;
                  _loc6_++;
               }
            }
            _loc3_ = EqpData(this._eqtData).inlayList;
            _loc4_ = int(_loc3_.length);
            this._stoneBox1.itemData = null;
            this._stoneBox2.itemData = null;
            this._stoneBox3.itemData = null;
            this._stoneBox4.itemData = null;
            this._stoneBox5.itemData = null;
            this._stoneBox6.itemData = null;
            _loc6_ = 0;
            while(_loc6_ < _loc4_)
            {
               _loc7_ = ItemFactory.createSingleItem(_loc3_[_loc6_].stoneId);
               _loc7_.canTrade = false;
               SimpleItemCell(_loc2_[_loc6_]).itemData = _loc7_;
               _loc6_++;
            }
            EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
         }
      }
      
      private function initView() : void
      {
         this._stoneBox1.addEventListener(MouseEvent.CLICK,this.deleteStoneHandler,false,0,true);
         this._stoneBox2.addEventListener(MouseEvent.CLICK,this.deleteStoneHandler,false,0,true);
         this._stoneBox3.addEventListener(MouseEvent.CLICK,this.deleteStoneHandler,false,0,true);
         this._stoneBox4.addEventListener(MouseEvent.CLICK,this.deleteStoneHandler,false,0,true);
         this._stoneBox5.addEventListener(MouseEvent.CLICK,this.deleteStoneHandler,false,0,true);
         this._stoneBox6.addEventListener(MouseEvent.CLICK,this.deleteStoneHandler,false,0,true);
         this._stoneBox1.addEventListener(MouseEvent.MOUSE_UP,this.inalyStoneHandler,false,0,true);
         this._stoneBox2.addEventListener(MouseEvent.MOUSE_UP,this.inalyStoneHandler,false,0,true);
         this._stoneBox3.addEventListener(MouseEvent.MOUSE_UP,this.inalyStoneHandler,false,0,true);
         this._stoneBox4.addEventListener(MouseEvent.MOUSE_UP,this.inalyStoneHandler,false,0,true);
         this._stoneBox5.addEventListener(MouseEvent.MOUSE_UP,this.inalyStoneHandler,false,0,true);
         this._stoneBox6.addEventListener(MouseEvent.MOUSE_UP,this.inalyStoneHandler,false,0,true);
      }
      
      private function inalyStoneHandler(param1:MouseEvent) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:StoneData = null;
         param1.stopImmediatePropagation();
         var _loc2_:SimpleItemCell = param1.currentTarget as SimpleItemCell;
         var _loc3_:DragManager = DragManager.getInstance();
         if(!_loc2_.itemData && Boolean(_loc3_.dragData))
         {
            if(ItemFactory.isItemAYuLian(this._eqtData.id))
            {
               if(!ItemFactory.isItemAGouYu(_loc3_.dragData.id))
               {
                  API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],CN.EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES[1]));
                  _loc3_.removeDragDataProxy();
                  return;
               }
               _loc4_ = this.getInalyCount();
               if(this._eqtData.inlayList.length >= _loc4_)
               {
                  API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_12,_loc4_));
               }
               else
               {
                  _loc5_ = int(this._eqtData.inlayList.length);
                  _loc6_ = 0;
                  while(_loc6_ < _loc5_)
                  {
                     _loc7_ = ItemFactory.createSingleItem(this._eqtData.inlayList[_loc6_].stoneId) as StoneData;
                     if(_loc7_.skillId == StoneData(_loc3_.dragData).skillId)
                     {
                        API.ui.addNotice(CN.EQUIP_STRENGTH_FAIL_PROMPT_13);
                        _loc3_.removeDragDataProxy();
                        return;
                     }
                     _loc6_++;
                  }
                  API.client.requestJadeInlay(this._eqtData.position,_loc3_.dragData.position);
               }
            }
         }
         _loc3_.removeDragDataProxy();
      }
      
      private function deleteStoneHandler(param1:MouseEvent) : void
      {
         param1.stopImmediatePropagation();
         if(API.dataCenter.isPackgeFull())
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
            return;
         }
         var _loc2_:SimpleItemCell = param1.currentTarget as SimpleItemCell;
         if(_loc2_.itemData)
         {
            if(ItemFactory.isItemAYuLian(this._eqtData.id))
            {
               API.client.requestJadeUninlay(this._eqtData.position,_loc2_.position);
            }
         }
      }
      
      private function itemDatachanged(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this._eqtData)
         {
            _loc2_ = this._eqtData.position;
            _loc3_ = this._eqtData.id;
            this._eqtData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc2_,0)) as EqpData;
            if(!this._eqtData || this._eqtData.id != _loc3_)
            {
               EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
               this._eqtData = null;
               onCloseBtnClick(null);
               return;
            }
         }
      }
   }
}

