package com.mxw.uifl.controls.cell
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.enums.CocoMoneyType;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class StorageWindowCell extends MCell
   {
      
      private var crashTimeMc:Sprite;
      
      private var equipAnimationF:MovieClip;
      
      private var aptitudeIcon:Sprite;
      
      private var lockedIcon:Sprite;
      
      public var itemIcon:Sprite;
      
      public var tf:TextField;
      
      public function StorageWindowCell()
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
         this.tf.mouseEnabled = false;
         this.tf.setTextFormat(_loc1_);
         this.tf.defaultTextFormat = _loc1_;
         this.tf.filters = BaseUtil.getGlowFilter(0);
         this.itemIcon.mouseEnabled = false;
      }
      
      public function setDataCount(param1:int) : void
      {
         this.tf.text = "" + param1;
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
      
      override public function removeData() : void
      {
         removeEventListener(MouseEvent.ROLL_OVER,this.updateToolTip);
         while(this.itemIcon.numChildren > 1)
         {
            this.itemIcon.removeChildAt(this.itemIcon.numChildren - 1);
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
         if(this.crashTimeMc)
         {
            removeChild(this.crashTimeMc);
            this.crashTimeMc = null;
         }
         this.value = null;
         this.buttonMode = false;
         this.tf.text = "";
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
         this.removeToolTip();
         this.removeLockedIcon();
         removeForbiddenIcon();
      }
      
      private function showIcon() : void
      {
         buttonMode = true;
         icon = PicTool.getItemPic(value.id,PicTool.ICON);
         if(icon != null)
         {
            setIcon(true);
         }
         if(value.hasOwnProperty("aptitude") && !EquipAptitudeUtil.shouldHideAptitudeIcon(value))
         {
            switch(value.aptitude)
            {
               case CocoEquip.APTITUDE_BLUE:
                  this.aptitudeIcon = new EquipAptitudeGreenF();
                  break;
               case CocoEquip.APTITUDE_GREEN:
                  this.aptitudeIcon = new EquipAptitudeBlueF();
                  break;
               case CocoEquip.APTITUDE_PURPLE:
                  this.aptitudeIcon = new EquipAptitudePurpleF();
                  break;
               case CocoEquip.APTITUDE_ORANGE:
                  this.aptitudeIcon = new UISwfMovieClipAgent("UISwf_EquipAptitudeIcon_EquipAptitudeOrangeF",true).mcIgnoreLoading;
            }
            if(this.aptitudeIcon)
            {
               this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
               this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
               addChild(this.aptitudeIcon);
            }
            if(value.aptitude == CocoEquip.APTITUDE_PURPLE || value.aptitude == CocoEquip.APTITUDE_ORANGE)
            {
               this.equipAnimationF = new EquipAnimationF();
               this.equipAnimationF.x = this.equipAnimationF.y = 3;
               this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
               addChild(this.equipAnimationF);
            }
         }
         if(Boolean(value.hasOwnProperty("crashTime")) && value.crashTime > 0)
         {
            this.crashTimeMc = BaseUtil.getImageText(CN.PET_EQPBROKENF) as Sprite;
            this.crashTimeMc.mouseChildren = this.crashTimeMc.mouseEnabled = false;
            this.crashTimeMc.x = 0;
            this.crashTimeMc.y = 0;
            addChild(this.crashTimeMc);
         }
         if(!value.canTrade)
         {
            this.lockedIcon = new LockedIcon();
            this.lockedIcon.x = 3;
            this.lockedIcon.y = 40 - this.lockedIcon.height - 3;
            addChild(this.lockedIcon);
         }
         if(value.count > 1)
         {
            this.tf.text = "" + value.count;
         }
         checkIsFitMe();
         this.showToolTip();
      }
      
      private function updateToolTip(param1:MouseEvent) : void
      {
         var _loc2_:IItem = null;
         if(value)
         {
            _loc2_ = API.dataCenter.getStorageItemBySlotFromList(value.position);
            if(_loc2_)
            {
               value = ItemFactory.IItem2ItemData(_loc2_);
               this.removeToolTip();
               checkIsFitMe();
               this.showToolTip();
            }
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
      
      override public function showToolTip() : void
      {
         itemTooltip = MToolTipItem.createToolTip(stage,this,value);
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
      
      override protected function __showIcon(param1:Event) : void
      {
         icon.mouseEnabled = false;
         this.itemIcon.addChild(icon);
      }
      
      private function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
   }
}

