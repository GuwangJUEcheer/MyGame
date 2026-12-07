package com.mxw.common.gameCommon.utils
{
   import com.mxw.common.tools.LangUtil;
   
   public class TimeAD
   {
      
      public function TimeAD()
      {
         super();
      }
      
      public static function timesMillSecToDate(param1:Number) : Date
      {
         var _loc2_:Date = new Date();
         _loc2_.time = param1;
         return _loc2_;
      }
      
      public static function timestampToString(param1:Number, param2:Boolean = false) : String
      {
         var _loc3_:Date = timesMillSecToDate(param1);
         var _loc4_:String = _loc3_.getFullYear() + "年".concat(buqiTwice(_loc3_.getMonth() + 1),"月",buqiTwice(_loc3_.getDate()),"日",buqiTwice(_loc3_.getHours()),"时");
         if(param2)
         {
            _loc4_ += buqiTwice(_loc3_.getMinutes()) + "分";
         }
         return _loc4_;
      }
      
      public static function seconds2DayHourMinute(param1:Number) : String
      {
         var _loc2_:String = null;
         var _loc3_:int = param1 / 3600;
         var _loc4_:int = (param1 - _loc3_ * 3600) / 60;
         param1 = param1 - _loc3_ * 3600 - _loc4_ * 60;
         _loc2_ = param1.toFixed(2) + LangUtil.get("COMMON_MIAO");
         if(_loc4_ > 0)
         {
            _loc2_ = _loc4_ + LangUtil.get("COMMON_FEN") + _loc2_;
         }
         if(_loc3_ > 0)
         {
            _loc2_ = _loc3_ + LangUtil.get("COMMON_SHI") + _loc2_;
         }
         return _loc2_;
      }
      
      public static function buqiTwice(param1:int) : String
      {
         if(param1 > 9)
         {
            return String(param1);
         }
         return "0".concat(String(param1));
      }
      
      public static function timestampToDate(param1:Number) : Date
      {
         var _loc2_:Date = null;
         _loc2_ = new Date((param1 - 116444520000000000) / 10000);
         _loc2_.setHours(_loc2_.getHours() + 10,_loc2_.getMinutes() + 1);
         return _loc2_;
      }
   }
}

