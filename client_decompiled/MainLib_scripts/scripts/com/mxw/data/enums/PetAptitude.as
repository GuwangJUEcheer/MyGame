package com.mxw.data.enums
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   
   public class PetAptitude
   {
      
      public static const NORMAL:int = 1;
      
      public static const EXCELLENCE:int = 2;
      
      public static const CRACKAJACK:int = 3;
      
      public static const PREEMINENCE:int = 4;
      
      public static const WEISHOU:int = 5;
      
      public static const ApitudeNames:Array = ["",LangUtil.get("PUTONG"),LangUtil.get("PET_YOUXIU"),LangUtil.get("PET_ZHUOYUE"),LangUtil.get("PET_XIYOU"),"尾兽"];
      
      public static const ColorArr:Array = [0,16777215,589593,40191,9503487,16776960];
      
      public function PetAptitude()
      {
         super();
      }
      
      public static function getApitudeName(param1:int) : String
      {
         return ApitudeNames[param1];
      }
      
      public static function getApitudeColor(param1:int, param2:Boolean = false) : uint
      {
         if(param2)
         {
            return UIConfig.UI_YELLOW;
         }
         return ColorArr[param1];
      }
   }
}

