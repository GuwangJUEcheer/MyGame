package com.mxw.uifl.controls.cell
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.Style;
   import com.mxw.data.enums.CocoMoneyType;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class ItemWindowCell extends MCell
   {
      
      private var crashTimeMc:Sprite;
      
      private var equipAnimationF:MovieClip;
      
      private var mythRainbowGlow:Sprite;
      
      private var _maskShape:Shape;
      
      private var lockedIcon:Sprite;
      
      public var itemIcon:Sprite;
      
      public var tf:TextField;
      
      private var aptitudeIcon:Sprite;
      
      public function ItemWindowCell()
      {
         super();
         this.itemIcon = new MGrid_background();
         this.itemIcon.x = 0;
         this.itemIcon.y = 0;
         addChild(this.itemIcon);
         this.tf = new TextField();
         this.tf.x = 1;
         this.tf.y = 24;
         this.tf.width = 37;
         this.tf.height = 16;
         this.tf.autoSize = TextFieldAutoSize.RIGHT;
         addChild(this.tf);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 12;
         _loc1_.color = 16777215;
         if(this.tf != null)
         {
            this.tf.mouseEnabled = false;
            this.tf.setTextFormat(_loc1_);
            this.tf.defaultTextFormat = _loc1_;
            this.tf.filters = BaseUtil.getGlowFilter(0);
         }
         if(this.itemIcon != null)
         {
            this.itemIcon.mouseEnabled = false;
         }
      }
      
      public function setFilters(param1:Boolean) : void
      {
         if(param1)
         {
            this.itemIcon.filters = null;
         }
         else
         {
            this.itemIcon.filters = Style.getDisableFilter();
         }
      }
      
      public function setDataCount(param1:int) : void
      {
         this.tf.text = (param1 > 0 ? param1 : "") + "";
      }
      
      override public function getCellComponent() : Sprite
      {
         return this;
      }
      
      private function removeLockedIcon() : void
      {
         if(Boolean(this.lockedIcon) && contains(this.lockedIcon))
         {
            removeChild(this.lockedIcon);
            this.lockedIcon = null;
         }
      }
      
      private function onDatReady(param1:Event) : void
      {
         if(value)
         {
            value.removeEventListener(ItemData.COMPELTE,this.onDatReady);
            this.showIcon();
         }
      }
      
      private function setCashIcon() : void
      {
         var _loc1_:Sprite = null;
         if(value.moneyType == CocoMoneyType.CASH)
         {
            _loc1_ = new MIconGoldYuanBaoF();
         }
         else if(value.moneyType == CocoMoneyType.CASH_BINF)
         {
            _loc1_ = new MIconGoldYuanBaoBindF();
         }
         if(_loc1_)
         {
            _loc1_.x = this.itemIcon.width - _loc1_.width;
            _loc1_.y = this.itemIcon.height - _loc1_.height;
            _loc1_.mouseChildren = _loc1_.mouseEnabled = false;
            this.itemIcon.addChild(_loc1_);
         }
      }
      
      override protected function singleClickHandler(param1:MouseEvent) : void
      {
         var _loc2_:MSpriteEvent = new MSpriteEvent(MSpriteEvent.MSPRITE_CLICK);
         if(param1.target is MButton3)
         {
            _loc2_.onClickfullBtn = true;
         }
         else
         {
            _loc2_.onClickfullBtn = false;
         }
         dispatchEvent(_loc2_);
         clickCount = 0;
      }
      
      override protected function doubleClickHandler(param1:MouseEvent) : void
      {
         var _loc2_:MSpriteEvent = null;
         if(!coolDownSprite)
         {
            _loc2_ = new MSpriteEvent(MSpriteEvent.MSPRITE_DOUBLE_CLICK);
            if(param1.target is MButton3)
            {
               _loc2_.onClickfullBtn = true;
            }
            else
            {
               _loc2_.onClickfullBtn = false;
            }
            dispatchEvent(_loc2_);
         }
      }
      
      private function addLingQiitemAnima() : void
      {
         if(ItemType.isItemALingQi(value.id))
         {
            if(!this.aptitudeIcon)
            {
               this.aptitudeIcon = new EquipAptitudePinkF();
               this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
               this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
               addChild(this.aptitudeIcon);
            }
            if(!this.equipAnimationF)
            {
               this.equipAnimationF = new EquipAnimationF();
               this.equipAnimationF.x = this.equipAnimationF.y = 3;
               this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
               addChild(this.equipAnimationF);
            }
         }
      }
      
      private function addRenJuItemFrame() : void
      {
         if(ItemType.isItemARenJu(value.id) && !this.aptitudeIcon)
         {
            this.aptitudeIcon = new EquipAptitudePinkF();
            this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
            this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
            addChild(this.aptitudeIcon);
            this.equipAnimationF = new EquipAnimationF();
            this.equipAnimationF.x = this.equipAnimationF.y = 3;
            this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
            addChild(this.equipAnimationF);
         }
      }
      
      private function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
      
      private function updateToolTip(param1:MouseEvent) : void
      {
         var _loc2_:IItem = null;
         if(value && (ItemType.isItemAZhuangBei(value.id) || ItemFactory.isItemAHuiZhang(value.id)))
         {
            _loc2_ = API.dataCenter.getItemBySlot(value.position,0);
            if(_loc2_)
            {
               value = ItemFactory.IItem2ItemData(_loc2_);
               this.removeToolTip();
               this.showToolTip();
            }
         }
      }
      
      private function showLokedIcon() : void
      {
         if(!this.lockedIcon)
         {
            this.lockedIcon = new LockedIcon();
            this.lockedIcon.x = 3;
            this.lockedIcon.y = 40 - this.lockedIcon.height - 3;
            addChild(this.lockedIcon);
         }
      }
      
      private function showIcon() : void
      {
         this.buttonMode = true;
         icon = PicTool.getItemPic(value.id,PicTool.ICON);
         if(icon != null)
         {
            setIcon(true);
         }
         this.showToolTip();
         if(value.hasOwnProperty("aptitude"))
         {
            this.aptitudeIcon = EquipAptitudeUtil.createAptitudeIconByItem(value);
            if(this.aptitudeIcon)
            {
               this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
               this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
               addChild(this.aptitudeIcon);
            }
            this.equipAnimationF = EquipAptitudeUtil.createEquipAnimationByItem(value);
            if(this.equipAnimationF)
            {
               this.equipAnimationF.x = this.equipAnimationF.y = 3;
               this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
               addChild(this.equipAnimationF);
            }
         }
         this.addLingQiitemAnima();
         this.addRenJuItemFrame();
         if(!value.canTrade)
         {
            this.showLokedIcon();
         }
         if(Boolean(value.hasOwnProperty("crashTime")) && value.crashTime > 0)
         {
            this.crashTimeMc = BaseUtil.getImageText(CN.PET_EQPBROKENF) as Sprite;
            this.crashTimeMc.mouseChildren = this.crashTimeMc.mouseEnabled = false;
            this.crashTimeMc.x = 0;
            this.crashTimeMc.y = 0;
            addChild(this.crashTimeMc);
         }
         this.tf.text = value.count > 1 ? value.count : "";
         checkIsFitMe();
      }
      
      public function getFullBtn() : MButton3
      {
         return null;
      }
      
      override public function removeRechargeBtn() : void
      {
      }
      
      public function setDataCount_ItemWindow(param1:int) : void
      {
         this.tf.text = (param1 > 1 ? param1 : "") + "";
         var _loc2_:IItem = API.dataCenter.getItemBySlot(value.position,0);
         if(_loc2_)
         {
            value = ItemFactory.IItem2ItemData(_loc2_);
            value.count = param1;
            if(!value.canTrade)
            {
               this.showLokedIcon();
            }
         }
      }
      
      override public function showToolTip() : void
      {
         this.removeToolTip();
         if(value)
         {
            itemTooltip = MToolTipItem.createToolTip(stage,this,value,API.dataCenter.getEquipedItemById(value.id));
         }
      }
      
      override public function setCellValue(param1:*) : void
      {
         this.removeData();
         if(param1)
         {
            value = param1 as ItemData;
            if(value.isDatReady)
            {
               this.showIcon();
            }
            else
            {
               value.addEventListener(ItemData.COMPELTE,this.onDatReady);
            }
         }
      }
      
      override public function getNumChildren() : Boolean
      {
         if(this.itemIcon.numChildren > 1)
         {
            return true;
         }
         return false;
      }
      
      override public function removeData() : void
      {
         removeEventListener(MouseEvent.ROLL_OVER,this.updateToolTip);
         while(this.itemIcon.numChildren > 1)
         {
            this.itemIcon.removeChildAt(this.itemIcon.numChildren - 1);
         }
         if(Boolean(this._maskShape) && Boolean(this._maskShape.parent))
         {
            this.removeChild(this._maskShape);
            this._maskShape = null;
         }
         if(this.aptitudeIcon)
         {
            removeChild(this.aptitudeIcon);
            this.aptitudeIcon = null;
         }
         if(this.equipAnimationF)
         {
            removeChild(this.equipAnimationF);
            this.equipAnimationF = null;
         }
         if(this.mythRainbowGlow)
         {
            if(this.mythRainbowGlow is ZBLingHuaBreathGlowF)
            {
               this.mythRainbowGlow.dispose();
            }
            removeChild(this.mythRainbowGlow);
            this.mythRainbowGlow = null;
         }
         if(this.crashTimeMc)
         {
            removeChild(this.crashTimeMc);
            this.crashTimeMc = null;
         }
         this.removeRechargeBtn();
         value = null;
         this.buttonMode = false;
         this.tf.text = "";
         this.removeToolTip();
         removeCoolDown();
         this.removeLockedIcon();
         removeForbiddenIcon();
      }
      
      override protected function drawIcon() : void
      {
         if(icon)
         {
            icon.x = Math.round(this.itemIcon.width - icon.width >> 1);
            icon.y = Math.round(this.itemIcon.height - icon.height >> 1);
         }
      }
      
      override protected function __showIcon(param1:Event) : void
      {
         icon.mouseEnabled = false;
         this.itemIcon.addChild(icon);
      }
      
      private function onDataCompelete(param1:DatManagerEvent) : void
      {
         this.drawIcon();
      }
      
      override public function getCellValue() : *
      {
         return value;
      }
   }
}

