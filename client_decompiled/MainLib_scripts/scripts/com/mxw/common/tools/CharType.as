package com.mxw.common.tools
{
   public class CharType
   {
      
      public static const CHAR_TYPE_NORMAL:int = 0;
      
      public static const CHAR_TYPE_1:int = 1;
      
      public static const CHAR_TYPE_2:int = 2;
      
      public static const CHAR_TYPE_3:int = 3;
      
      public static const NameAry:Array = [LangUtil.get("CHARACTER_LEIXING_TXT_1"),LangUtil.get("CHARACTER_LEIXING_TXT_2"),LangUtil.get("CHARACTER_LEIXING_TXT_3"),LangUtil.get("CHARACTER_LEIXING_TXT_4")];
      
      public function CharType()
      {
         super();
      }
      
      public static function getCharTypeForCharName(param1:int) : String
      {
         if(param1 == CHAR_TYPE_NORMAL)
         {
            return "";
         }
         return NameAry[param1];
      }
      
      public static function getCharTypeName(param1:int) : String
      {
         return NameAry[param1];
      }
   }
}

