package com.mxw.uifl.base.utils
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   
   public class BaseLoading extends Sprite
   {
      
      private static var _loadingMap:Dictionary;
      
      public function BaseLoading()
      {
         super();
      }
      
      public static function showLoading(param1:DisplayObjectContainer, param2:int, param3:int, param4:Point) : void
      {
         var _loc5_:String = null;
         var _loc6_:BaseLoading = null;
         if(_loadingMap == null)
         {
            _loadingMap = new Dictionary();
         }
         if(param1)
         {
            _loc5_ = param1.name;
            if(_loadingMap[_loc5_] == null)
            {
               _loadingMap[_loc5_] = new BaseLoading();
            }
            _loc6_ = _loadingMap[_loc5_];
            _loc6_.draw(param2,param3);
            _loc6_.x = param4.x;
            _loc6_.y = param4.y;
            param1.addChild(_loc6_);
         }
      }
      
      public static function hideLoading(param1:DisplayObjectContainer) : void
      {
         if(_loadingMap == null)
         {
            return;
         }
         var _loc2_:BaseLoading = _loadingMap[param1.name];
         if(_loc2_)
         {
            _loc2_.destory();
         }
         delete _loadingMap[param1.name];
      }
      
      private function draw(param1:int, param2:int) : void
      {
         var _loc3_:Graphics = null;
         var _loc4_:uint = 0;
         var _loc5_:DisplayObject = null;
         if(param1 > 0 && param2 > 0)
         {
            _loc3_ = this.graphics;
            _loc4_ = 10044523 * Math.random();
            _loc3_.clear();
            _loc3_.beginFill(_loc4_,0);
            _loc3_.drawRect(0,0,param1,param2);
            _loc3_.endFill();
            _loc5_ = new MLoading();
            _loc5_.x = param1 - _loc5_.width >> 1;
            _loc5_.y = param2 - _loc5_.height >> 1;
            addChild(_loc5_);
         }
      }
      
      private function destory() : void
      {
         var _loc1_:* = undefined;
         while(numChildren)
         {
            _loc1_ = getChildAt(numChildren - 1);
            removeChild(_loc1_);
            _loc1_ = null;
         }
         if(parent)
         {
            parent.removeChild(this);
         }
      }
   }
}

