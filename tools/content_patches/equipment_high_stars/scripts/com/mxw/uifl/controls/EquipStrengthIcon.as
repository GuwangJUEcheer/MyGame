package com.mxw.uifl.controls
{
   import com.mxw.data.equip.EquipInlayInfo;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class EquipStrengthIcon extends Sprite
   {
      
      public var tf:TextField;
      
      public var goldDiamond:Sprite;
      
      public var blueDiamond:Sprite;
      
      public var background:Sprite;
      
      public function EquipStrengthIcon()
      {
         super();
         mouseEnabled = mouseChildren = false;
         this.background.visible = this.tf.visible = this.goldDiamond.visible = this.blueDiamond.visible = false;
      }
      
      public static function isShowGoldIcon(param1:Array) : Boolean
      {
         var _loc2_:Boolean = false;
         var _loc3_:EquipInlayInfo = null;
         if(Boolean(param1) && param1.length >= 5)
         {
            _loc2_ = true;
            for each(_loc3_ in param1)
            {
               if(_loc3_.stoneLevel < 6)
               {
                  _loc2_ = false;
                  break;
               }
            }
            return _loc2_;
         }
         return false;
      }
      
      public function setStrengthInfo(param1:int, param2:Boolean) : void
      {
         this.background.visible = this.tf.visible = this.goldDiamond.visible = this.blueDiamond.visible = false;
         if(param1 > 0)
         {
            this.background.visible = true;
            if(param2 && param1 >= 17 || !param2 && param1 >= 10 && param1 <= 11)
            {
               this.tf.visible = false;
               this.goldDiamond.visible = false;
               this.blueDiamond.visible = true;
            }
            else
            {
               this.tf.visible = true;
               this.tf.text = param1 + "";
               this.goldDiamond.visible = this.blueDiamond.visible = false;
            }
         }
      }
      
      public function setInlayInfo() : void
      {
         this.background.visible = this.goldDiamond.visible = true;
      }
   }
}

