package com.mxw.uifl.controls.cell
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.item.CocoPet;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class TradeWindowPetCell extends MCell
   {
      
      private var selectBtn:MButton3;
      
      public var petIcon_1:MovieClip;
      
      public var itemIcon:MovieClip;
      
      public var itemName:TextField;
      
      public function TradeWindowPetCell()
      {
         super();
         this.init();
      }
      
      override public function showToolTip() : void
      {
         var _loc1_:Object = {
            "name":CocoPet(value).name,
            "level":CocoPet(value).level,
            "id":CocoPet(value).itemId,
            "status":CocoPet(value).status,
            "aptitude":CocoPet(value).aptitude
         };
         itemTooltip = MToolTipItem.createToolTip(stage,this.itemIcon,_loc1_);
      }
      
      override public function setCellValue(param1:*) : void
      {
         var _loc2_:PortraitHead = null;
         this.removeData();
         if(param1)
         {
            value = param1;
            buttonMode = true;
            this.petIcon_1.visible = false;
            this.itemIcon.visible = true;
            _loc2_ = new PortraitHead(true,40,40,PortraitHead.TYPE_PET);
            _loc2_.skin = value.itemId;
            _loc2_.x = this.itemIcon.width >> 1;
            _loc2_.y = this.itemIcon.height >> 1;
            this.itemIcon.addChild(_loc2_);
            this.itemName.text = value.name + "(" + PetAptitude.getApitudeName(value.aptitude) + ")";
            this.itemName.textColor = PetAptitude.getApitudeColor(value.aptitude);
            this.selectBtn.visible = true;
         }
      }
      
      override public function removeData() : void
      {
         while(this.itemIcon.numChildren > 1)
         {
            this.itemIcon.removeChildAt(this.itemIcon.numChildren - 1);
         }
         super.value = null;
         this.buttonMode = false;
         this.itemName.text = "";
         this.selectBtn.visible = false;
         this.petIcon_1.visible = true;
         this.itemIcon.visible = false;
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
      
      private function init() : void
      {
         this.itemIcon = new UISwfMovieClipAgent("UISwf_Trade_petIcon",true).mcIgnoreLoading;
         addChild(this.itemIcon);
         this.petIcon_1 = BaseUtil.getImageText(CN.PET_TRADE_ICON) as MovieClip;
         addChild(this.petIcon_1);
         this.itemName = new TextField();
         this.itemName.x = 44;
         this.itemName.y = 4;
         this.itemName.width = 97;
         this.itemName.height = 18;
         addChild(this.itemName);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 12;
         _loc1_.color = 16777215;
         if(this.itemName != null)
         {
            this.itemName.mouseEnabled = false;
            this.itemName.setTextFormat(_loc1_);
            this.itemName.defaultTextFormat = _loc1_;
            this.itemName.filters = BaseUtil.getGlowFilter(0);
         }
         this.petIcon_1.mouseEnabled = false;
         this.petIcon_1.visible = true;
         this.itemIcon.visible = false;
         this.selectBtn = new MButtonF();
         this.selectBtn.text = CN.MAIL_EXAMINE;
         this.selectBtn.x = 95;
         this.selectBtn.y = 20;
         this.selectBtn.isScale9Grid = true;
         this.selectBtn.visible = false;
         addChild(this.selectBtn);
         this.selectBtn.addEventListener(MouseEvent.CLICK,this.onClickSelectBtn);
      }
      
      private function onClickSelectBtn(param1:MouseEvent) : void
      {
         API.ui.content.showPetInfoWindow(value);
      }
   }
}

