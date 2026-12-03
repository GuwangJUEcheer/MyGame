package com.mxw.uifl.utils
{
   import com.mxw.common.gameCommon.config.Config;
   
   public class TraceUtil
   {
      
      public function TraceUtil()
      {
         super();
      }
      
      public static function debugTrace(... rest) : void
      {
         if(Config.openDebugTrace)
         {
            trace(rest);
         }
      }
      
      public static function traceArray(param1:Array) : void
      {
         var _loc2_:* = undefined;
         for(_loc2_ in param1)
         {
            if(!(_loc2_ is Array))
            {
               if(!(_loc2_ is Object))
               {
                  debugTrace("key" + "[" + _loc2_ + "]" + param1[_loc2_]);
               }
            }
         }
      }
   }
}

