package com.mxw.uifl.controls.cell
{
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.GradientTextField;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class TradeWindowCell extends MCell
   {
      
      public var itemName:TextField;
      
      private var gradientItemName:GradientTextField;
      
      public var itemIcon:Sprite;
      
      public var tf:TextField;
      
      private var equipAnimationF:MovieClip;
      
      private var aptitudeIcon:Sprite;
      
      public function TradeWindowCell()
      {
         super();
         this.itemIcon = new MGrid_background();
         this.itemIcon.x = 0;
         this.itemIcon.y = 0;
         addChild(this.itemIcon);
         this.tf = new TextField();
         this.tf.x = 0;
         this.tf.y = 22;
         this.tf.width = 30;
         this.tf.height = 18;
         this.tf.mouseEnabled = this.tf.selectable = false;
         addChild(this.tf);
         this.itemName = new TextField();
         this.itemName.x = 44;
         this.itemName.y = 11;
         this.itemName.width = 97;
         this.itemName.height = 18;
         this.itemName.mouseEnabled = this.itemName.selectable = false;
         addChild(this.itemName);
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
         if(this.itemName != null)
         {
            this.itemName.mouseEnabled = false;
            this.itemName.setTextFormat(_loc1_);
            this.itemName.defaultTextFormat = _loc1_;
            this.itemName.filters = BaseUtil.getGlowFilter(0);
         }
         this.gradientItemName = new GradientTextField(97,_loc1_);
         this.gradientItemName.colors = ItemFactory.ZB_LINGHUA_TRUE_COLORS;
         this.gradientItemName.alphas = ItemFactory.ZB_LINGHUA_TRUE_ALPHAS;
         this.gradientItemName.ratios = ItemFactory.ZB_LINGHUA_TRUE_RATIOS;
         this.gradientItemName.x = this.itemName.x;
         this.gradientItemName.y = this.itemName.y;
         if(this.itemIcon != null)
         {
            this.itemIcon.mouseEnabled = false;
         }
      }
      
      override public function showToolTip() : void
      {
         itemTooltip = MToolTipItem.createToolTip(stage,this.itemIcon,value);
      }
      
      override public function setCellValue(param1:*) : void
      {
         this.removeData();
         if(param1)
         {
            value = param1;
            buttonMode = true;
            icon = PicTool.getItemPic(value.id,PicTool.ICON);
            if(param1.hasOwnProperty("aptitude"))
            {
               this.aptitudeIcon = EquipAptitudeUtil.createAptitudeIconByItem(param1);
               if(this.aptitudeIcon)
               {
                  this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
                  this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
                  addChild(this.aptitudeIcon);
               }
               this.equipAnimationF = EquipAptitudeUtil.createEquipAnimationByItem(param1);
               if(this.equipAnimationF)
               {
                  this.equipAnimationF.x = this.equipAnimationF.y = 3;
                  this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
                  addChild(this.equipAnimationF);
               }
            }
            icon.mouseEnabled = false;
            icon.x = (this.itemIcon.width - icon.width) / 2;
            icon.y = (this.itemIcon.height - icon.height) / 2;
            this.itemIcon.addChild(icon);
            if(ItemFactory.isMythRainbowItem(value))
            {
               this.itemName.visible = false;
               this.itemName.text = "";
               this.gradientItemName.text = value.name;
               if(!this.gradientItemName.parent)
               {
                  addChild(this.gradientItemName);
               }
            }
            else
            {
               if(this.gradientItemName.parent)
               {
                  removeChild(this.gradientItemName);
               }
               this.itemName.visible = true;
               this.itemName.text = value.name;
            }
            if(value.count > 1)
            {
               this.tf.text = "" + value.count;
            }
            this.showToolTip();
         }
      }
      
      override public function removeData() : void
      {
         while(this.itemIcon.numChildren > 1)
         {
            this.itemIcon.removeChildAt(this.itemIcon.numChildren - 1);
         }
         if(this.aptitudeIcon != null && Boolean(this.aptitudeIcon.parent))
         {
            removeChild(this.aptitudeIcon);
            this.aptitudeIcon = null;
         }
         if(this.equipAnimationF != null && Boolean(this.equipAnimationF.parent))
         {
            removeChild(this.equipAnimationF);
            this.equipAnimationF = null;
         }
         super.value = null;
         this.buttonMode = false;
         if(this.gradientItemName.parent)
         {
            removeChild(this.gradientItemName);
         }
         this.itemName.visible = true;
         this.itemName.text = "";
         this.tf.text = "";
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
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
   }
}

