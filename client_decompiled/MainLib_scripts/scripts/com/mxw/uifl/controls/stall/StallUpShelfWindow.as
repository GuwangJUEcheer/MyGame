package com.mxw.uifl.controls.stall
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoItem;
   import com.mxw.data.item.CocoPet;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class StallUpShelfWindow extends UIWindow
   {
      
      private static const MAX_MONEY:Number = 999999999;
      
      public static const WUPING_UP_OPERATION:int = 0;
      
      public static const BUY_OPERATION:int = 1;
      
      public static const PET_UP_OPERATION:int = 2;
      
      public static const MONEY_UP_OPERATION:int = 3;
      
      private var _ybIcon:DisplayObject;
      
      private var _countItem:FormItem2;
      
      private var _data:Object;
      
      private var _totalPriceLabel:MLabel;
      
      private var _icon:SimpleItemCell;
      
      private var _operation:int = 0;
      
      private var _nameLabel:MLabel;
      
      private var _playerName:String;
      
      private var _upShelfBtn:MButton3;
      
      private var _goldItem:MTextInput2;
      
      private var _nameField:MTextInput2;
      
      private var _goldIcon:DisplayObject;
      
      private var _yuanBaoItem:MTextInput2;
      
      private var _itemData:Object;
      
      public function StallUpShelfWindow()
      {
         super(166,186,true);
         startDragY = -1;
      }
      
      public function setData(param1:Object, param2:int = 0, param3:String = "") : void
      {
         var _loc4_:String = null;
         var _loc5_:Sprite = null;
         var _loc6_:PortraitHead = null;
         this._operation = param2;
         this._data = param1;
         this._playerName = param3;
         if(!parent)
         {
            PopUpMananger.centerWindow(this,true);
         }
         if(this._operation == BUY_OPERATION)
         {
            if(StallWindow.ISTABBTNMONEY)
            {
               this._goldItem.text = this._data.money.isJingBi == true ? "0" : this._data.money.jingBi;
               this._yuanBaoItem.text = this._data.money.isJingBi == true ? this._data.money.yuanBao + "" : "0";
               this._upShelfBtn.text = CN.SHOP_BUY;
               title = CN.STALL_UPSHELF_WINDOW_TITEL;
               if(this._data.money.isJingBi)
               {
                  _loc4_ = "UISwf_UpStallMoney_JinBiIcon";
               }
               else
               {
                  _loc4_ = "UISwf_UpStallMoney_YuanbaoIcon";
               }
               _loc5_ = new UISwfMovieClipAgent(_loc4_,true).mcIgnoreLoading;
               _loc5_.x = (this._icon.width - 34) / 2;
               _loc5_.y = (this._icon.height - 34) / 2;
               this._icon.label = "";
               this._icon.addChild(_loc5_);
            }
            else
            {
               this._goldItem.text = this._data.point + "";
               this._yuanBaoItem.text = this._data.cash + "";
               this._upShelfBtn.text = CN.SHOP_BUY;
               title = CN.STALL_UPSHELF_WINDOW_TITEL;
               if(this._data.item is CocoPet)
               {
                  this._itemData = new Object();
                  this._itemData.id = this._data.itemId;
                  this._itemData.name = this._data.name;
                  this._itemData.count = 1;
                  _loc6_ = new PortraitHead(true,this._icon.width - 4,this._icon.height - 4,PortraitHead.TYPE_PET);
                  _loc6_.skin = this._data.item.itemId;
                  this._icon.setIcon(_loc6_);
               }
               else
               {
                  this._itemData = ItemFactory.IItem2ItemData(this._data.item);
                  this._icon.itemData = this._itemData as ItemData;
               }
            }
         }
         else
         {
            this._itemData = param1;
            this._goldItem.text = "0";
            this._yuanBaoItem.text = "0";
            this._upShelfBtn.text = CN.STALL_UPSHELF_WINDOW_UP_SHELF;
            title = CN.STALL_UP_SHELF_BUTTON_NAME;
            if(this._operation == PET_UP_OPERATION)
            {
               this._itemData = new Object();
               this._itemData.id = this._data.itemId;
               this._itemData.name = this._data.name;
               this._itemData.count = 1;
               _loc6_ = new PortraitHead(true,this._icon.width - 4,this._icon.height - 4,PortraitHead.TYPE_PET);
               _loc6_.skin = this._data.itemId;
               this._icon.setIcon(_loc6_);
            }
            else
            {
               this._icon.itemData = this._itemData as ItemData;
            }
         }
         this._goldItem.enableInput = this._yuanBaoItem.enableInput = this._operation == BUY_OPERATION ? false : true;
         if(this._data.type == CocoItem.MONEY_ITEM)
         {
            this._nameField.text = this._data.money.isJingBi == true ? LangUtil.get("ITMEWINDOW_MONEY") : LangUtil.get("ITMEWINDOW_YUANBAO");
            this._countItem.contentText = this._data.money.isJingBi == true ? this._data.money.jingBi + "" : this._data.money.yuanBao + "";
         }
         else
         {
            this._nameField.text = this._itemData.name;
            this._countItem.contentText = this._itemData.count + "";
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         PopUpMananger.removeWindow(this);
      }
      
      private function upShelfHandler(param1:MouseEvent) : void
      {
         switch(this._operation)
         {
            case WUPING_UP_OPERATION:
            case PET_UP_OPERATION:
               this.upShelf();
               break;
            case BUY_OPERATION:
               this.buyItem();
         }
      }
      
      private function sureToUpShelf(param1:int) : void
      {
         if(this._operation == WUPING_UP_OPERATION)
         {
            API.client.requestStallAddItemToStall(this._itemData.category,this._itemData.position,this._itemData.count,Number(this._goldItem.text),Number(this._yuanBaoItem.text));
         }
         else
         {
            API.client.requestStallAddPetToStall(CocoPet(this._data).uniqueId,Number(this._goldItem.text),Number(this._yuanBaoItem.text));
         }
         this.onCloseBtnClick(null);
      }
      
      private function upShelf() : void
      {
         if(Number(this._goldItem.text) > 0 || Number(this._yuanBaoItem.text) > 0)
         {
            if(int(this._goldItem.text) > StallUpShelfWindow.MAX_MONEY)
            {
               MDialog.showMessageDialog(CN.STALL_UPSHELF_WINDOW_MDIALOG_1,stage);
               return;
            }
            if(Number(this._yuanBaoItem.text) > StallUpShelfWindow.MAX_MONEY)
            {
               MDialog.showMessageDialog(CN.STALL_UPSHELF_WINDOW_MDIALOG_2,stage);
               return;
            }
            if(Boolean(this._itemData.hasOwnProperty("price")) && Number(this._goldItem.text) < this._itemData.price * 1 / 3 && Number(this._yuanBaoItem.text) == 0)
            {
               MDialog.showMessageDialog(CN.STALL_UPSHELF_WINDOW_MDIALOG_3,stage,this.sureToUpShelf);
            }
            else
            {
               this.sureToUpShelf(1);
            }
         }
         else
         {
            MDialog.showMessageDialog(CN.STALL_UPSHELF_WINDOW_MDIALOG_4,stage);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._nameLabel = new MGlowLabel();
         this._nameLabel.x = _contentBg.x + UIConfig.CONTENT_GAP;
         this._nameLabel.y = _contentBg.y + 2;
         this._nameLabel.text = CN.STALL_UPSHELF_WINDOW_ITEM_NAME;
         this._nameLabel.adjustContent = false;
         this._nameLabel.width = 95;
         addChild(this._nameLabel);
         this._icon = new SimpleItemCell();
         addChild(this._icon);
         this._icon.y = _contentBg.y + 6;
         this._icon.x = _contentBg.x + _contentBg.width - this._icon.width - UIConfig.BORDER_GAP;
         this._nameField = new MTextInput2();
         this._nameField.align = "center";
         this._nameField.color = 16777215;
         this._nameField.setSize(85,20);
         this._nameField.setPosition(_contentBg.x + UIConfig.CONTENT_GAP,this._nameLabel.y + this._nameLabel.height + 2);
         addChild(this._nameField);
         this._countItem = new FormItem2(false);
         this._countItem.contentColor = 16777215;
         this._countItem.setTitleAndContentSize(40,97);
         addChild(this._countItem);
         this._countItem.x = this._nameField.x;
         this._countItem.y = this._nameField.y + this._nameField.height + 3;
         this._totalPriceLabel = new MGlowLabel();
         addChild(this._totalPriceLabel);
         this._totalPriceLabel.adjustContent = false;
         this._totalPriceLabel.width = 40;
         this._totalPriceLabel.text = CN.DIALOG_NEED_MONEY_STRING + "：";
         this._totalPriceLabel.x = this._nameField.x;
         this._totalPriceLabel.y = this._countItem.y + this._countItem.height;
         this._goldItem = new MTextInput2();
         this._goldItem.width = 98;
         this._goldItem.paddingLeft = 21;
         this._goldItem.align = "left";
         this._goldItem.color = UIConfig.UI_ORANGE;
         this._goldItem.enableInput = true;
         this._goldItem.textField.restrict = "0-9";
         this._goldItem.textField.maxChars = 9;
         this._goldItem.x = this._totalPriceLabel.x + this._totalPriceLabel.width;
         this._goldItem.y = this._totalPriceLabel.y;
         this._goldIcon = new MIconGoldCoinF();
         this._goldIcon.x = this._goldItem.x + 3;
         this._goldIcon.y = this._goldItem.y + 2;
         addChild(this._goldItem);
         addChild(this._goldIcon);
         this._goldItem.invalidateNow();
         this._yuanBaoItem = new MTextInput2();
         this._yuanBaoItem.width = 98;
         this._yuanBaoItem.paddingLeft = 21;
         this._yuanBaoItem.align = "left";
         this._yuanBaoItem.color = UIConfig.UI_ORANGE;
         this._yuanBaoItem.enableInput = true;
         this._yuanBaoItem.textField.restrict = "0-9";
         this._yuanBaoItem.textField.maxChars = 9;
         this._yuanBaoItem.x = this._goldItem.x;
         this._yuanBaoItem.y = this._goldItem.y + this._goldItem.height + 3;
         this._ybIcon = new MIconGoldYuanBaoF();
         this._ybIcon.x = this._yuanBaoItem.x + 3;
         this._ybIcon.y = this._yuanBaoItem.y + 3;
         addChild(this._yuanBaoItem);
         addChild(this._ybIcon);
         this._yuanBaoItem.invalidateNow();
         this._upShelfBtn = new MButtonF();
         this._upShelfBtn.isScale9Grid = true;
         this._upShelfBtn.text = CN.STALL_UPSHELF_WINDOW_UP_SHELF;
         this._upShelfBtn.addEventListener(MouseEvent.CLICK,this.upShelfHandler,false,0,true);
         this._upShelfBtn.y = _height - this._upShelfBtn.height - UIConfig.BORDER_GAP;
         this._upShelfBtn.x = (_width - this._upShelfBtn.width) / 2;
         addChild(this._upShelfBtn);
         this._upShelfBtn.isDelay = true;
         this._countItem.title = CN.STALL_UPSHELF_WINDOW_COUNT;
      }
      
      private function buyItem() : void
      {
         if(this._data)
         {
            if(StallWindow.ISTABBTNMONEY)
            {
               if(this._data.money.isJingBi)
               {
                  if(this._data.money.yuanBao > API.dataCenter.cashMoney)
                  {
                     API.ui.addNotice(CN.SORRY_DEFICIENCY_COIN);
                     return;
                  }
               }
               else if(this._data.money.jingBi > API.dataCenter.cocoNuts)
               {
                  API.ui.addNotice(CN.UNION_QUITE_SORRY_NOT_COIN_YOU);
                  return;
               }
            }
            else
            {
               if(this._data.point > API.dataCenter.cocoNuts)
               {
                  API.ui.addNotice(CN.UNION_QUITE_SORRY_NOT_COIN_YOU);
                  return;
               }
               if(this._data.cash > API.dataCenter.cashMoney)
               {
                  API.ui.addNotice(CN.SORRY_DEFICIENCY_COIN);
                  return;
               }
            }
            API.client.requestStallBuyItem(this._data.characterid,this._playerName,this._data.uid);
            this.onCloseBtnClick(null);
         }
      }
   }
}

