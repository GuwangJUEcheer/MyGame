package com.mxw.uifl.controls.cell
{
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   
   public class ShenQiCell extends MCell
   {
      
      public var _isMyself:Boolean;
      
      public var bg:Sprite;
      
      public var equipNameText:TextField;
      
      private var equipAnimationF:MovieClip;
      
      public var part:Number;
      
      private var aptitudeIcon:Sprite;
      
      public function ShenQiCell()
      {
         super();
         this.init();
      }
      
      private function updateToolTip(param1:MouseEvent) : void
      {
         if(!itemTooltip)
         {
            this.showToolTip();
         }
      }
      
      protected function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
      
      override public function setCellValue(param1:*) : void
      {
         this.removeData();
         if(param1)
         {
            addEventListener(MouseEvent.ROLL_OVER,this.updateToolTip,false,0,true);
            buttonMode = true;
            this.equipNameText.visible = false;
            value = param1;
            icon = PicTool.getItemPic(value.id,PicTool.ICON_ADVANCE);
            if(icon != null)
            {
               setIcon(true);
            }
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
      
      override public function removeData() : void
      {
         removeEventListener(MouseEvent.ROLL_OVER,this.updateToolTip);
         while(this.bg.numChildren > 1)
         {
            this.bg.removeChildAt(this.numChildren - 1);
         }
         if(Boolean(icon) && contains(icon))
         {
            removeChild(icon);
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
         this.equipNameText.text = "";
         icon = null;
         value = null;
         this.removeToolTip();
         buttonMode = false;
      }
      
      override public function showToolTip() : void
      {
         var _loc1_:Object = null;
         itemTooltip = MToolTipItem.createShenqiToolTip(stage,this,value);
      }
      
      override protected function __showIcon(param1:Event) : void
      {
         var _loc2_:Point = null;
         icon.mouseEnabled = false;
         _loc2_ = BaseUtil.getOrigin(this.bg.width,this.bg.height,icon.width,icon.height);
         icon.x = _loc2_.x;
         icon.y = _loc2_.y;
         addChild(icon);
      }
      
      private function init() : void
      {
         this.bg = new MGrid_background();
         addChild(this.bg);
         this.equipNameText = new TextField();
         this.equipNameText.width = 40;
         this.equipNameText.height = 20;
         this.equipNameText.visible = false;
         addChild(this.equipNameText);
         this.equipNameText.mouseEnabled = false;
         this.equipNameText.mouseWheelEnabled = false;
         this.equipNameText.width = 200;
         this.equipNameText.height = 200;
      }
      
      override protected function drawIcon() : void
      {
      }
   }
}

