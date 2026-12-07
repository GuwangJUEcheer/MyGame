package com.mxw.common.gameCommon.utils
{
   import com.mxw.uifl.utils.TraceUtil;
   
   public class ObjectAccessor
   {
      
      public function ObjectAccessor()
      {
         super();
      }
      
      public static function getFromObject(param1:Object, param2:*) : *
      {
         if(param1 == null)
         {
            return null;
         }
         if(param2 == null)
         {
            return param1;
         }
         if(param2 is String)
         {
            param2 = param2.split(".");
         }
         var _loc3_:Object = param1;
         var _loc4_:int = 0;
         while(_loc4_ < param2.length)
         {
            if(_loc3_ == null || !_loc3_.hasOwnProperty(param2[_loc4_]))
            {
               return null;
            }
            _loc3_ = _loc3_[param2[_loc4_]];
            if(_loc3_ == null)
            {
               TraceUtil.debugTrace("Warning：getFromObject：找不到" + param2[_loc4_]);
               return null;
            }
            _loc4_++;
         }
         return _loc3_;
      }
   }
}

