package com.mxw.uifl.controls.success
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class SuccessWindowCell extends MCell
   {
      
      public var selectMc:Sprite;
      
      private var itemIcon:Sprite;
      
      private var equipAnimationF:MovieClip;
      
      private var tf:TextField;
      
      private var aptitudeIcon:Sprite;
      
      public function SuccessWindowCell()
      {
         super();
         this.itemIcon = new MGrid_background();
         this.itemIcon.x = 0;
         this.itemIcon.y = 0;
         addChild(this.itemIcon);
         this.selectMc = new Mc_YellowIcon();
         this.selectMc.x = -3;
         this.selectMc.y = -3;
         addChild(this.selectMc);
         this.selectMc.visible = false;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 12;
         _loc1_.color = 16777215;
         this.tf = new TextField();
         this.tf.x = 2;
         this.tf.y = 22;
         this.tf.width = 37;
         this.tf.height = 18;
         this.tf.autoSize = TextFieldAutoSize.RIGHT;
         addChild(this.tf);
         if(this.tf != null)
         {
            this.tf.text = "";
            this.tf.mouseEnabled = false;
            this.tf.setTextFormat(_loc1_);
            this.tf.defaultTextFormat = _loc1_;
            this.tf.filters = BaseUtil.getGlowFilter(0);
         }
      }
      
      public function setDataCount(param1:int) : void
      {
         this.tf.text = "";
         if(param1 > 0)
         {
            value.count = param1;
            this.tf.text = (param1 > 1 ? param1 : "") + "";
         }
         else
         {
            this.removeData();
         }
      }
      
      override public function showToolTip() : void
      {
         itemTooltip = MToolTipItem.createToolTip(stage,this,value,API.dataCenter.getEquipedItemById(value.id));
      }
      
      override public function get height() : Number
      {
         return 40;
      }
      
      private function updateToolTip(param1:MouseEvent) : void
      {
         var _loc2_:IItem = null;
         var _loc3_:ItemData = null;
         if(Boolean(value) && Boolean(itemTooltip))
         {
            _loc2_ = API.dataCenter.getItemBySlot(value.position,value.category);
            if(_loc2_)
            {
               _loc3_ = ItemFactory.IItem2ItemData(_loc2_);
               value = _loc3_;
               this.removeToolTip();
               this.showToolTip();
            }
         }
      }
      
      public function set selectState(param1:Boolean) : void
      {
         this.selectMc.visible = param1;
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
         value = null;
         this.tf.text = "";
         this.buttonMode = false;
         this.removeToolTip();
      }
      
      override public function get width() : Number
      {
         return 40;
      }
      
      private function showIcon() : void
      {
         this.buttonMode = true;
         icon = PicTool.getItemPic(value.id);
         this.__showIcon(null);
         this.tf.text = value.count > 1 ? value.count : "";
         this.showToolTip();
      }
      
      private function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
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
      
      override protected function __showIcon(param1:Event) : void
      {
         if(value.hasOwnProperty("aptitude"))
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
            }
            if(this.aptitudeIcon)
            {
               this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
               this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
               addChild(this.aptitudeIcon);
            }
            if(value.aptitude == CocoEquip.APTITUDE_PURPLE)
            {
               this.equipAnimationF = new EquipAnimationF();
               this.equipAnimationF.x = this.equipAnimationF.y = 3;
               this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
               addChild(this.equipAnimationF);
            }
         }
         var _loc2_:Point = BaseUtil.getOrigin(this.itemIcon.width,this.itemIcon.height,icon.width,icon.height);
         icon.x = _loc2_.x;
         icon.y = _loc2_.y;
         this.itemIcon.addChild(icon);
      }
   }
}

