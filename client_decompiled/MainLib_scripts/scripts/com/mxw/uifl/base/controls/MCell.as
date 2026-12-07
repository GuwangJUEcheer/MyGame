package com.mxw.uifl.base.controls
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.uifl.base.display.MSprite;
   import com.mxw.uifl.controls.GirdCool;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class MCell extends MSprite
   {
      
      public var icon:MovieClip;
      
      protected var forbiddenIcon:Sprite;
      
      public var itemTooltip:MToolTip;
      
      public var value:*;
      
      protected var coolDownSprite:GirdCool;
      
      public function MCell()
      {
         super();
      }
      
      public function getCellComponent() : Sprite
      {
         return this;
      }
      
      public function setIconVisible(param1:Boolean) : void
      {
         if(this.icon)
         {
            this.icon.visible = param1;
         }
         if(this.itemTooltip)
         {
            this.itemTooltip.visible = param1;
         }
      }
      
      public function removeData() : void
      {
         while(this.numChildren > 0)
         {
            this.removeChildAt(this.numChildren - 1);
         }
         this.value = null;
         this.buttonMode = false;
      }
      
      public function removeRechargeBtn() : void
      {
      }
      
      private function onMouseRollOver(param1:MouseEvent) : void
      {
      }
      
      protected function drawIcon() : void
      {
         if(this.icon)
         {
            this.icon.x = Math.round(width - this.icon.width >> 1);
            this.icon.y = Math.round(height - this.icon.height >> 1);
         }
      }
      
      public function checkIsFitMe() : void
      {
         if(this.value is ItemData)
         {
            if(ItemData(this.value).isFitMe())
            {
               if(this.forbiddenIcon)
               {
                  removeChild(this.forbiddenIcon);
                  this.forbiddenIcon = null;
               }
            }
            else if(!this.forbiddenIcon)
            {
               this.forbiddenIcon = new ForbiddenIconF();
               this.forbiddenIcon.mouseChildren = this.forbiddenIcon.mouseEnabled = false;
               this.forbiddenIcon.x = 3;
               this.forbiddenIcon.y = 40 - this.forbiddenIcon.height - 3;
               addChild(this.forbiddenIcon);
            }
         }
      }
      
      public function showToolTip() : void
      {
      }
      
      public function showCoolDown(param1:int, param2:int) : void
      {
         if(!this.coolDownSprite)
         {
            this.coolDownSprite = new GirdCool();
            this.addChild(this.coolDownSprite);
         }
         if(param1 <= 0)
         {
            this.removeCoolDown();
            return;
         }
         this.coolDownSprite.setCoolDown(param2 - param1,param2);
      }
      
      private function onMouseRollOut(param1:MouseEvent) : void
      {
      }
      
      public function setCellValue(param1:*) : void
      {
         this.showToolTip();
      }
      
      protected function removeForbiddenIcon() : void
      {
         if(Boolean(this.forbiddenIcon) && contains(this.forbiddenIcon))
         {
            removeChild(this.forbiddenIcon);
            this.forbiddenIcon = null;
         }
      }
      
      public function getNumChildren() : Boolean
      {
         if(this.numChildren > 1)
         {
            return true;
         }
         return false;
      }
      
      protected function __showIcon(param1:Event) : void
      {
         this.icon.mouseEnabled = false;
         this.addChild(this.icon);
      }
      
      public function getCellIcon() : MovieClip
      {
         return this.icon;
      }
      
      public function getCellValue() : *
      {
         return this.value;
      }
      
      public function setIcon(param1:Boolean = false) : void
      {
         if(param1)
         {
            this.__showIcon(null);
            this.drawIcon();
         }
      }
      
      protected function removeCoolDown() : void
      {
         if(this.coolDownSprite)
         {
            this.coolDownSprite.destroy();
            this.coolDownSprite = null;
         }
      }
   }
}

