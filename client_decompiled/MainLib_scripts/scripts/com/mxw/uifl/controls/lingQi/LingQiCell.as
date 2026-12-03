package com.mxw.uifl.controls.lingQi
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class LingQiCell extends MCell
   {
      
      private static const SLOT_NAME:String = "灵器";
      
      public var _isMyself:Boolean;
      
      private var bg:Sprite;
      
      private var equipNameText:TextField;
      
      private var equipAnimationF:MovieClip;
      
      public var part:Number;
      
      private var aptitudeIcon:Sprite;
      
      public function LingQiCell()
      {
         super();
         this.initUI();
      }
      
      private function updateToolTip(param1:MouseEvent) : void
      {
         if(!itemTooltip)
         {
            this.showToolTip();
         }
      }
      
      private function initUI() : void
      {
         this.bg = new MGrid_background();
         addChild(this.bg);
         this.equipNameText = new TextField();
         this.equipNameText.width = this.bg.width;
         this.equipNameText.height = 20;
         this.equipNameText.y = 13;
         this.equipNameText.defaultTextFormat = this.format();
         this.equipNameText.text = SLOT_NAME;
         this.equipNameText.mouseEnabled = this.equipNameText.mouseWheelEnabled = false;
         addChild(this.equipNameText);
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
            this.equipNameText.visible = false;
            addEventListener(MouseEvent.ROLL_OVER,this.updateToolTip,false,0,true);
            buttonMode = true;
            value = param1;
            icon = PicTool.getItemPic(value.id,PicTool.ICON);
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
            this.bg.removeChildAt(this.bg.numChildren - 1);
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
         this.equipNameText.text = SLOT_NAME;
         this.equipNameText.visible = true;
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
      
      private function format() : TextFormat
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.color = UIConfig.UI_ORANGE;
         _loc1_.size = 12;
         _loc1_.align = "center";
         return _loc1_;
      }
      
      override protected function drawIcon() : void
      {
      }
   }
}

