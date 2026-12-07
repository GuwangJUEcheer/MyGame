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
   import com.mxw.data.stall.StallItemInfo;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.controls.GradientTextField;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.managers.MenuManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextFormat;
   
   public class StallItemRenderer extends Sprite implements ICellRenderer
   {
      
      private var _data:StallItemInfo;
      
      private var _itemIcon:SimpleItemCell;
      
      private var _salePrize:MLabel;
      
      public var goldItem:MTextInput2;
      
      private var _moneyType:MLabel;
      
      public var overBackground:DisplayObject;
      
      private var _nameLabel:MLabel;
      
      private var _gradientNameLabel:GradientTextField;
      
      private var _viewBtn:MButton3;
      
      public var yuanBaoItem:MTextInput2;
      
      private var _itemBackground:Sprite;
      
      private var _ybIcon:DisplayObject;
      
      private var _height:Number = 50;
      
      private var _width:Number = 220;
      
      private var _listData:ListData;
      
      private var _goldIcon:DisplayObject;
      
      public var line:DisplayObject;
      
      private var _selected:Boolean;
      
      public function StallItemRenderer()
      {
         super();
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,this._width,this._height);
         graphics.endFill();
         this.createView();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this.overBackground.visible = false;
         }
      }
      
      private function viewPetInfoHandler(param1:MouseEvent) : void
      {
         API.ui.content.showPetInfoWindow(this._data.item);
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         if(this._selected)
         {
            this.overHandler(null);
         }
         else
         {
            this.outHandler(null);
         }
      }
      
      private function createView() : void
      {
         this.line = new LineHPicF();
         this.line.width = this._width;
         this.line.y = this._height - this.line.height;
         addChild(this.line);
         this.overBackground = new MSelected_background1();
         this.overBackground.width = this._width;
         this.overBackground.height = this._height;
         addChild(this.overBackground);
         this.overBackground.visible = false;
         this.goldItem = new MTextInput2();
         this.goldItem.align = "left";
         this.goldItem.setSize(100,21);
         this.goldItem.paddingLeft = 21;
         this.goldItem.x = 117;
         this.goldItem.y = 2;
         addChild(this.goldItem);
         this.yuanBaoItem = new MTextInput2();
         this.yuanBaoItem.align = "left";
         this.yuanBaoItem.setSize(100,21);
         this.yuanBaoItem.paddingLeft = 21;
         this.yuanBaoItem.x = 117;
         this.yuanBaoItem.y = 24;
         addChild(this.yuanBaoItem);
         this._goldIcon = new MIconGoldCoinF();
         this._goldIcon.x = this.goldItem.x + 3;
         this._goldIcon.y = this.goldItem.y + 3;
         addChild(this._goldIcon);
         this.goldItem.invalidateNow();
         this._ybIcon = new MIconGoldYuanBaoF();
         this._ybIcon.x = this.yuanBaoItem.x + 3;
         this._ybIcon.y = this.yuanBaoItem.y + 2;
         addChild(this._ybIcon);
         this.yuanBaoItem.invalidateNow();
         this._itemBackground = new MSelected_background() as Sprite;
         this._itemBackground.width = this.goldItem.width;
         this._itemBackground.height = this.goldItem.height;
         this._itemBackground.mouseEnabled = false;
         this.addChild(this._itemBackground);
         this._itemBackground.x = this.yuanBaoItem.x;
         this._itemBackground.y = this.yuanBaoItem.y;
         this._itemBackground.visible = false;
         this._itemIcon = new SimpleItemCell();
         addChild(this._itemIcon);
         this._itemIcon.x = 2;
         this._itemIcon.y = 4;
         this._nameLabel = new MGlowLabel();
         this._nameLabel.setPosition(this._itemIcon.x + this._itemIcon.width,12);
         this._nameLabel.setSize(74,20);
         this._nameLabel.color = 2003199;
         this._nameLabel.showTip = false;
         this._nameLabel.adjustContent = false;
         addChild(this._nameLabel);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 12;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         this._gradientNameLabel = new GradientTextField(74,_loc1_);
         this._gradientNameLabel.colors = ItemFactory.ZB_LINGHUA_TRUE_COLORS;
         this._gradientNameLabel.alphas = ItemFactory.ZB_LINGHUA_TRUE_ALPHAS;
         this._gradientNameLabel.ratios = ItemFactory.ZB_LINGHUA_TRUE_RATIOS;
         this._gradientNameLabel.x = this._nameLabel.x;
         this._gradientNameLabel.y = this._nameLabel.y;
         this._gradientNameLabel.visible = false;
         addChild(this._gradientNameLabel);
         this._moneyType = new MGlowLabel();
         this._moneyType.setPosition(this._itemIcon.x + this._itemIcon.width,12);
         this._moneyType.visible = false;
         this._moneyType.setSize(74,20);
         this._moneyType.color = 2003199;
         this._moneyType.showTip = false;
         this._moneyType.adjustContent = false;
         addChild(this._moneyType);
         this._salePrize = new MGlowLabel();
         this._salePrize.setPosition(this.goldItem.x,this._goldIcon.y - 2);
         this._salePrize.visible = false;
         this._salePrize.setSize(100,20);
         this._salePrize.color = UIConfig.UI_ORANGE;
         this._salePrize.showTip = false;
         this._salePrize.adjustContent = false;
         addChild(this._salePrize);
         this._viewBtn = new MButtonF();
         this._viewBtn.visible = false;
         this._viewBtn.text = CN.MAIL_EXAMINE;
         this._viewBtn.width = UIConfig.btn_width_two;
         this._viewBtn.x = this._nameLabel.x;
         this._viewBtn.y = 20;
         addChild(this._viewBtn);
         this._viewBtn.addEventListener(MouseEvent.CLICK,this.viewPetInfoHandler,false,0,true);
         this.scrollRect = new Rectangle(0,0,this._width,this._height);
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
         if(this._data && this._listData.owner.parent == API.ui.content.myStallWindow && this._data.type != CocoItem.PET && this._data.type != CocoItem.MONEY_ITEM)
         {
            this._itemIcon.addEventListener(MouseEvent.CLICK,this.clickItemIconHandler);
            this._itemIcon.buttonMode = this._itemIcon.useHandCursor = true;
         }
         else
         {
            this._itemIcon.removeEventListener(MouseEvent.CLICK,this.clickItemIconHandler);
            this._itemIcon.buttonMode = this._itemIcon.useHandCursor = false;
         }
      }
      
      private function clickItemIconHandler(param1:MouseEvent) : void
      {
         var _loc2_:Point = new Point(21,21);
         _loc2_ = this._itemIcon.localToGlobal(_loc2_);
         MenuManager.getInstance().showMenu([LangUtil.get("MENU_FADAOLIAOTIANKUANG")],_loc2_,this._itemIcon.itemData);
      }
      
      public function set data(param1:Object) : void
      {
         if(param1)
         {
            this._data = param1 as StallItemInfo;
            this.drawItem();
            this.dolayout();
         }
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this.overBackground.visible = true;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      private function dolayout() : void
      {
         if(this._data.type == CocoItem.MONEY_ITEM)
         {
            this._moneyType.y = 6;
            this._nameLabel.y = this._moneyType.y + this._moneyType.height;
            this._goldIcon.y = this._ybIcon.y;
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      private function drawItem() : void
      {
         var _loc1_:PortraitHead = null;
         var _loc2_:ItemData = null;
         var _loc3_:String = null;
         var _loc4_:Sprite = null;
         if(this._data.type != CocoItem.MONEY_ITEM)
         {
            this._goldIcon.visible = this._ybIcon.visible = true;
            this._moneyType.visible = this._salePrize.visible = false;
            if(this._data.item.type == CocoItem.PET)
            {
               this._nameLabel.visible = true;
               this._gradientNameLabel.visible = false;
               this._nameLabel.width = 84;
               this._nameLabel.y = 0;
               this._viewBtn.visible = true;
               this._nameLabel.htmlText = PetAddValue.getPetDetailColorName(CocoPet(this._data.item));
               _loc1_ = new PortraitHead(true,this._itemIcon.width - 4,this._itemIcon.height - 4,PortraitHead.TYPE_PET);
               _loc1_.skin = this._data.item.itemId;
               this._itemIcon.setIcon(_loc1_);
               this._itemIcon.label = "1";
            }
            else
            {
               this._nameLabel.width = 74;
               this._viewBtn.visible = false;
               _loc2_ = ItemFactory.IItem2ItemData(this._data.item);
               this._itemIcon.itemData = _loc2_;
               if(ItemFactory.isMythRainbowItem(_loc2_))
               {
                  this._nameLabel.visible = false;
                  this._gradientNameLabel.visible = true;
                  this._gradientNameLabel.text = _loc2_.name;
               }
               else
               {
                  this._gradientNameLabel.visible = false;
                  this._nameLabel.visible = true;
                  this._nameLabel.text = _loc2_.name;
               }
               this._itemIcon.label = _loc2_.count + "";
            }
            this.goldItem.text = this._data.point + "";
            this.yuanBaoItem.text = this._data.cash + "";
            if(this._data.cash > 0)
            {
               this._itemBackground.visible = true;
            }
            else
            {
               this._itemBackground.visible = false;
            }
         }
         else
         {
            this._nameLabel.visible = true;
            this._gradientNameLabel.visible = false;
            this._moneyType.visible = this._salePrize.visible = true;
            if(this._data.money.isJingBi)
            {
               _loc3_ = "UISwf_UpStallMoney_JinBiIcon";
            }
            else
            {
               _loc3_ = "UISwf_UpStallMoney_YuanbaoIcon";
            }
            _loc4_ = new UISwfMovieClipAgent(_loc3_,true).mcIgnoreLoading;
            _loc4_.x = (this._itemIcon.width - 34) / 2;
            _loc4_.y = (this._itemIcon.height - 34) / 2;
            this._itemIcon.label = "";
            this._itemIcon.addChild(_loc4_);
            this._nameLabel.text = this._data.money.isJingBi == true ? this._data.money.jingBi + "" : this._data.money.yuanBao + "";
            this.goldItem.text = "";
            this.yuanBaoItem.text = this._data.money.isJingBi == true ? this._data.money.yuanBao + "" : this._data.money.jingBi + "";
            this._itemBackground.visible = false;
            this._goldIcon.visible = !this._data.money.isJingBi;
            this._ybIcon.visible = this._data.money.isJingBi;
            this._moneyType.text = this._data.money.isJingBi == true ? LangUtil.get("ITMEWINDOW_MONEY") : LangUtil.get("ITMEWINDOW_YUANBAO");
            this._salePrize.text = LangUtil.get("SALE_LABEL");
         }
      }
   }
}

