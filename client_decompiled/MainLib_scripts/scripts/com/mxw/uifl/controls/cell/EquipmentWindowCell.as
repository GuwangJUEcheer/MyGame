package com.mxw.uifl.controls.cell
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.EquipStrengthIcon;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class EquipmentWindowCell extends MCell
   {
      
      public var _maskMc:MovieClip;
      
      private var aptitudeIcon:Sprite;
      
      private var crashTimeMc:Sprite;
      
      private var equipAnimationF:MovieClip;
      
      private var mythRainbowGlow:Sprite;
      
      private var strengthIcon:EquipStrengthIcon;
      
      public var _isMyself:Boolean;
      
      public var equipNameText:TextField;
      
      private var inlayIcon:EquipStrengthIcon;
      
      public var part:Number;
      
      public function EquipmentWindowCell()
      {
         super();
         mouseEnabled = true;
         mouseChildren = false;
         if(this._maskMc)
         {
            this._maskMc.visible = this._maskMc.mouseEnabled = false;
         }
         if(this.equipNameText)
         {
            this.equipNameText.mouseEnabled = false;
            this.equipNameText.mouseWheelEnabled = false;
            BaseUtil.setAsCommonFont(this.equipNameText);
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
         if(Boolean(icon) && contains(icon))
         {
            removeChild(icon);
         }
         icon = null;
         value = null;
         this.removeToolTip();
         buttonMode = false;
         if(this._maskMc)
         {
            this._maskMc.visible = false;
         }
         this.equipNameText.visible = true;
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
         if(this.strengthIcon)
         {
            removeChild(this.strengthIcon);
            this.strengthIcon = null;
         }
         if(this.inlayIcon)
         {
            removeChild(this.inlayIcon);
            this.inlayIcon = null;
         }
         if(this.crashTimeMc)
         {
            removeChild(this.crashTimeMc);
            this.crashTimeMc = null;
         }
      }
      
      private function showIcon() : void
      {
         buttonMode = true;
         this.equipNameText.visible = false;
         icon = PicTool.getItemPic(value.id,PicTool.ICON);
         if(icon != null)
         {
            setIcon(true);
         }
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
         if(Boolean(value.hasOwnProperty("crashTime")) && value.crashTime > 0)
         {
            this.crashTimeMc = BaseUtil.getImageText(CN.PET_EQPBROKENF) as Sprite;
            this.crashTimeMc.mouseChildren = this.crashTimeMc.mouseEnabled = false;
            this.crashTimeMc.x = 0;
            this.crashTimeMc.y = 0;
            addChild(this.crashTimeMc);
         }
         if(!ItemFactory.isItemAYuLian(value.id))
         {
            this.strengthIcon = new EquipStrengthIconF();
            this.strengthIcon.setStrengthInfo(value.strengthLevel,false);
            this.strengthIcon.x = -2;
            this.strengthIcon.y = 26;
            this.strengthIcon.visible = value.strengthLevel > 0 ? true : false;
            addChild(this.strengthIcon);
         }
         if(EquipStrengthIcon.isShowGoldIcon(value.inlayList) && !ItemFactory.isItemAYuLian(value.id))
         {
            this.inlayIcon = new EquipStrengthIconF();
            this.inlayIcon.setInlayInfo();
            this.inlayIcon.x = 26;
            this.inlayIcon.y = 26;
            addChild(this.inlayIcon);
         }
         if(this._maskMc)
         {
            this._maskMc.visible = value.endure == 0 ? true : false;
         }
         this.showToolTip();
      }
      
      protected function updateToolTip(param1:MouseEvent) : void
      {
         var _loc2_:IItem = null;
         var _loc3_:ItemData = null;
         var _loc4_:Object = null;
         if(value)
         {
            if(this._isMyself)
            {
               _loc2_ = API.dataCenter.getItemBySlot(value.position,ItemType.EQUIPPED);
               if(_loc2_)
               {
                  _loc3_ = ItemFactory.IItem2ItemData(_loc2_);
                  value = _loc3_;
                  this.removeToolTip();
                  this.showToolTip();
               }
            }
            else
            {
               _loc4_ = API.dataCenter.getItemByOtherSlot(value.position,0);
               if(_loc4_)
               {
                  value = _loc4_;
                  this.removeToolTip();
                  this.showToolTip();
               }
            }
         }
         removeEventListener(MouseEvent.ROLL_OVER,this.updateToolTip);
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
      
      override public function showToolTip() : void
      {
         var _loc1_:Object = null;
         if(!this._isMyself)
         {
            _loc1_ = API.dataCenter.getEquipedItemById(value.id);
         }
         itemTooltip = MToolTipItem.createToolTip(stage,this,value,_loc1_);
      }
      
      protected function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
   }
}

