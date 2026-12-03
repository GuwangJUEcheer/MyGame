package com.mxw.common.gameCommon.managers
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   
   public class DepthManager
   {
      
      public function DepthManager()
      {
         super();
      }
      
      public static function isBottom(param1:DisplayObject) : Boolean
      {
         var _loc2_:DisplayObjectContainer = param1.parent;
         if(_loc2_ == null)
         {
            return true;
         }
         return _loc2_.getChildIndex(param1) == 0;
      }
      
      public static function isJustAbove(param1:DisplayObject, param2:DisplayObject) : Boolean
      {
         return isJustBelow(param2,param1);
      }
      
      public static function bringToBottom(param1:DisplayObject) : void
      {
         var _loc2_:DisplayObjectContainer = param1.parent;
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.getChildIndex(param1) != 0)
         {
            _loc2_.setChildIndex(param1,0);
         }
      }
      
      public static function isJustBelow(param1:DisplayObject, param2:DisplayObject) : Boolean
      {
         var _loc3_:DisplayObjectContainer = param1.parent;
         if(_loc3_ == null)
         {
            return false;
         }
         if(param2.parent != _loc3_)
         {
            return false;
         }
         return _loc3_.getChildIndex(param1) == _loc3_.getChildIndex(param2) - 1;
      }
      
      public static function isTop(param1:DisplayObject) : Boolean
      {
         var _loc2_:DisplayObjectContainer = param1.parent;
         if(_loc2_ == null)
         {
            return true;
         }
         return _loc2_.numChildren - 1 == _loc2_.getChildIndex(param1);
      }
      
      public static function bringToTop(param1:DisplayObject, param2:int = -1) : void
      {
         var _loc3_:DisplayObjectContainer = param1.parent;
         if(_loc3_ == null)
         {
            return;
         }
         var _loc4_:int = param2 == -1 ? int(_loc3_.numChildren - 1) : int(param2 - 1);
         if(_loc4_ <= 0)
         {
            _loc4_ = 0;
         }
         if(_loc3_.getChildIndex(param1) != _loc4_)
         {
            _loc3_.setChildIndex(param1,_loc4_);
         }
      }
   }
}

