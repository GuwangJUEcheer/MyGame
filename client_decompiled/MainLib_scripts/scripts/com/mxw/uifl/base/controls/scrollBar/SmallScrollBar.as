package com.mxw.uifl.base.controls.scrollBar
{
   import fl.controls.ScrollBar;
   
   public class SmallScrollBar extends ScrollBar
   {
      
      private static var defaultStyles:Object = {
         "downArrowDisabledSkin":"SmallScrollArrowDown_disabledSkin",
         "downArrowDownSkin":"SmallScrollArrowDown_downSkin",
         "downArrowOverSkin":"SmallScrollArrowDown_overSkin",
         "downArrowUpSkin":"SmallScrollArrowDown_upSkin",
         "thumbDisabledSkin":"SmallScrollThumb_disabledSkin",
         "thumbDownSkin":"SmallScrollThumb_downSkin",
         "thumbOverSkin":"SmallScrollThumb_overSkin",
         "thumbUpSkin":"SmallScrollThumb_upSkin",
         "trackDisabledSkin":"SmallScrollTrack_skin",
         "trackDownSkin":"SmallScrollTrack_skin",
         "trackOverSkin":"SmallScrollTrack_skin",
         "trackUpSkin":"SmallScrollTrack_skin",
         "upArrowDisabledSkin":"SmallScrollArrowUp_disabledSkin",
         "upArrowDownSkin":"SmallScrollArrowUp_downSkin",
         "upArrowOverSkin":"SmallScrollArrowUp_overSkin",
         "upArrowUpSkin":"SmallScrollArrowUp_upSkin",
         "thumbIcon":"SmallScrollBar_thumbIcon",
         "repeatDelay":500,
         "repeatInterval":35
      };
      
      public function SmallScrollBar()
      {
         super();
      }
      
      public static function getStyleDefinition() : Object
      {
         return defaultStyles;
      }
   }
}

