package com.mxw.uifl.base.controls
{
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.DisplayObject;
   
   public class MTabButton extends MButton3
   {
      
      public function MTabButton()
      {
         super();
         upTextColor = overTextColor = downTextColor = disabledTextColor = 16577692;
         textFilters = MButton3.getGlowFilter(6824704);
      }
      
      override protected function updateState() : void
      {
         updateTextState();
         var _loc1_:Array = new Array();
         if(_state != MButton3.STATE_DISABLED)
         {
            _loc1_.push(StyleUtil.getLightFilter(StyleUtil.skinFilters[_state]));
         }
         else
         {
            _loc1_.push(StyleUtil.getLightFilter(StyleUtil.skinFilters[MButton3.STATE_UP]));
         }
         var _loc2_:DisplayObject = _selected ? selectedUpSkin : upSkin;
         if(_loc2_)
         {
            _loc2_.filters = _loc1_;
         }
      }
      
      override public function set enabled(param1:Boolean) : void
      {
         super.enabled = param1;
         selected = !param1;
      }
   }
}

