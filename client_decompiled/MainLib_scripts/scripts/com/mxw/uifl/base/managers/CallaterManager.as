package com.mxw.uifl.base.managers
{
   import com.mxw.common.API;
   import flash.events.Event;
   
   public class CallaterManager
   {
      
      private static var _isWait:Boolean;
      
      private static var _methodMaps:Array = [];
      
      public function CallaterManager()
      {
         super();
      }
      
      private static function enterFrameHandler(param1:Event) : void
      {
         var _loc5_:Function = null;
         var _loc6_:Object = null;
         API.stage.removeEventListener(Event.ENTER_FRAME,enterFrameHandler);
         _isWait = false;
         var _loc2_:Array = _methodMaps.splice(0,_methodMaps.length);
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _loc2_[_loc4_].fun;
            _loc6_ = _loc2_[_loc4_].args;
            if(_loc6_ != null)
            {
               _loc5_(_loc6_);
            }
            else
            {
               _loc5_();
            }
            _loc4_++;
         }
      }
      
      public static function callater(param1:Function, param2:Object = null) : void
      {
         var _loc3_:int = int(_methodMaps.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(_methodMaps[_loc4_].fun == param1)
            {
               _methodMaps.splice(_loc4_,1);
               break;
            }
            _loc4_++;
         }
         _methodMaps.push({
            "fun":param1,
            "args":param2
         });
         if(!_isWait)
         {
            _isWait = true;
            API.stage.addEventListener(Event.ENTER_FRAME,enterFrameHandler);
         }
      }
   }
}

