package com.mxw.uifl.chat
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   
   public class SystemMsg
   {
      
      public function SystemMsg()
      {
         super();
      }
      
      public static function pickupItemMsg(param1:String, param2:int = 1) : String
      {
         return CN.CHAR_PICKUP_ITEM_MSG.concat("(",param1,param2,"个)");
      }
      
      public static function gainFame(param1:int) : String
      {
         return CN.CHAR_GAIN_FAME.concat("(+",param1,")");
      }
      
      public static function pickupItemMsgById(param1:int, param2:int, param3:int = 1) : String
      {
         var _loc4_:String = StringTool.getItemString(param1,"name");
         return pickupItemMsg(_loc4_,param3);
      }
      
      public static function loseGold(param1:int) : String
      {
         return CN.CHAR_LOSE_GOLD.concat("(",param1,")");
      }
      
      public static function gGainExp(param1:int) : String
      {
         return CN.replaceString(CN.CHAR_GGAIN_EXP,param1);
      }
      
      public static function levelUpMsg(param1:int) : String
      {
         return CN.replaceString(CN.CHAR_LEVEL_UP_MSG,param1);
      }
      
      public static function gainGold(param1:int) : String
      {
         return CN.CHAR_GAIN_GOLD.concat("(+",param1,")");
      }
   }
}

