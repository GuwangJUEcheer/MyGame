package com.mxw.uifl.controls.guwan
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class KapianItemCell extends MCell
   {
      
      public var tf:TextField;
      
      public var itemIcon:Sprite;
      
      public function KapianItemCell()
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
            this.tf.autoSize = TextFieldAutoSize.RIGHT;
            this.tf.setTextFormat(_loc1_);
            this.tf.defaultTextFormat = _loc1_;
            this.tf.filters = BaseUtil.getGlowFilter(0);
         }
         if(this.itemIcon != null)
         {
            this.itemIcon.mouseEnabled = false;
         }
      }
      
      override public function removeData() : void
      {
         while(this.itemIcon.numChildren > 1)
         {
            this.itemIcon.removeChildAt(this.itemIcon.numChildren - 1);
         }
         removeRechargeBtn();
         value = null;
         this.buttonMode = false;
         this.tf.text = "";
         this.removeToolTip();
         removeCoolDown();
         removeForbiddenIcon();
      }
      
      public function setCount(param1:int) : void
      {
         this.tf.text = param1 > 0 ? param1.toString() : "";
      }
      
      override protected function __showIcon(param1:Event) : void
      {
         icon.mouseEnabled = false;
         this.itemIcon.addChild(icon);
      }
      
      private function _updateToolTip(param1:Event) : void
      {
         removeEventListener(Event.ENTER_FRAME,this._updateToolTip);
         this.showToolTip();
      }
      
      override public function setCellValue(param1:*) : void
      {
         this.removeData();
         if(param1)
         {
            value = param1;
            this.buttonMode = true;
            icon = PicTool.getItemPic(value.id);
            if(icon != null)
            {
               setIcon(true);
            }
            addEventListener(Event.ENTER_FRAME,this._updateToolTip,false,0,true);
         }
      }
      
      override public function showToolTip() : void
      {
         if(Boolean(value.hasOwnProperty("help")) && Boolean(value.help))
         {
            value.help = value.help.replace(CN.ITEM_WINDOW_SHOW_ITEM_TIP,"");
            value.help += CN.ITEM_WINDOW_SHOW_ITEM_TIP;
         }
         itemTooltip = MToolTipItem.createToolTip(stage,this,value);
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

