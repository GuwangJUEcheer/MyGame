package com.mxw.common.gameCommon.utils
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Stage;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class DisplayUtil
   {
      
      public function DisplayUtil()
      {
         super();
      }
      
      public static function addChildren(param1:DisplayObjectContainer, param2:Array) : void
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            param1.addChild(param2[_loc3_]);
            _loc3_++;
         }
      }
      
      public static function getdivxy(param1:DisplayObject, param2:DisplayObject, param3:String) : Number
      {
         var _loc4_:Object = getxy(param1);
         var _loc5_:Object = getxy(param2);
         return _loc5_[param3] - _loc4_[param3];
      }
      
      public static function replaceChild(param1:DisplayObject, param2:DisplayObject, param3:Object = null) : *
      {
         var _loc4_:String = null;
         var _loc5_:DisplayObjectContainer = null;
         var _loc6_:int = 0;
         for(_loc4_ in param3)
         {
            if(param3[_loc4_] == null)
            {
               param2[_loc4_] = param1[_loc4_];
            }
            else
            {
               param2[_loc4_] = param3[_loc4_];
            }
         }
         _loc5_ = param1.parent;
         if(_loc5_ != null)
         {
            _loc6_ = _loc5_.getChildIndex(param1);
            _loc5_.removeChild(param1);
            _loc5_.addChildAt(param2,_loc6_);
         }
         return param2;
      }
      
      public static function getdiv(param1:DisplayObject, param2:DisplayObject) : Number
      {
         var _loc3_:Object = getxy(param1);
         var _loc4_:Object = getxy(param2);
         return Math.sqrt(Math.pow(_loc4_.x - _loc3_.x,2) + Math.pow(_loc4_.y - _loc3_.y,2));
      }
      
      public static function attachMovie(param1:MovieClip, param2:String, param3:Array, param4:Object, param5:String, param6:int, param7:String = null) : *
      {
         var _loc8_:* = InstanceManager.createInstance(param2,param3);
         if(_loc8_ == null)
         {
            return null;
         }
         param1.addChild(_loc8_);
         _loc8_.name = param5;
         if(param1.numChildren >= param6)
         {
            param1.setChildIndex(_loc8_,param6);
         }
         union(_loc8_,param4);
         return _loc8_;
      }
      
      public static function changeContainerSecretly(param1:DisplayObject, param2:DisplayObjectContainer) : void
      {
         var _loc3_:Rectangle = param1.getRect(param2);
         param2.addChild(param1);
         param1.x = _loc3_.x;
         param1.y = _loc3_.y;
      }
      
      public static function union(param1:*, param2:*) : Number
      {
         var _loc4_:* = undefined;
         var _loc3_:Number = 0;
         for(_loc4_ in param2)
         {
            _loc3_++;
            param1[_loc4_] = param2[_loc4_];
         }
         return _loc3_;
      }
      
      public static function rootFind(param1:DisplayObject) : Array
      {
         var _loc2_:Array = [param1];
         while(true)
         {
            param1 = param1.parent;
            if(!param1)
            {
               break;
            }
            _loc2_.push(param1);
         }
         return _loc2_;
      }
      
      public static function getxy(param1:DisplayObject) : Object
      {
         var _loc5_:* = undefined;
         var _loc6_:DisplayObject = null;
         var _loc2_:Array = rootFind(param1);
         var _loc3_:Number = 0;
         var _loc4_:Number = 0;
         for(_loc5_ in _loc2_)
         {
            _loc6_ = _loc2_[_loc5_];
            _loc3_ += _loc6_.x;
            _loc4_ += _loc6_.y;
         }
         return {
            "x":_loc3_,
            "y":_loc4_
         };
      }
      
      public static function removeChild(param1:DisplayObject) : void
      {
         var _loc2_:DisplayObjectContainer = param1.parent;
         if(_loc2_ != null)
         {
            _loc2_.removeChild(param1);
         }
      }
      
      public static function outOfStage(param1:DisplayObject, param2:Boolean = true) : Boolean
      {
         var _loc5_:Point = null;
         var _loc6_:Rectangle = null;
         var _loc7_:Rectangle = null;
         var _loc3_:Boolean = false;
         var _loc4_:Stage = param1.stage;
         if(_loc4_)
         {
            if(param1.width > 0)
            {
               _loc6_ = param1.getRect(_loc4_);
            }
            else
            {
               _loc5_ = param1.localToGlobal(new Point(0,0));
               _loc6_ = new Rectangle(_loc5_.x,_loc5_.y,2,2);
            }
            _loc7_ = new Rectangle(0,0,Config.STAGE_WIDTH,Config.STAGE_HEIGHT);
            return !_loc6_.intersects(_loc7_);
         }
         if(!param2)
         {
            if(param1 is IALayerItem)
            {
               _loc5_ = ALayerManager.getInstance().container.localToGlobal(new Point(0,0));
               _loc5_.x += param1.x;
               _loc5_.y += param1.y;
               _loc6_ = new Rectangle(_loc5_.x,_loc5_.y,2,2);
               _loc7_ = new Rectangle(0,0,Config.STAGE_WIDTH,Config.STAGE_HEIGHT);
               return !_loc6_.intersects(_loc7_);
            }
         }
         return _loc3_;
      }
      
      public static function getsec(param1:DisplayObject, param2:DisplayObject) : Number
      {
         var _loc3_:Object = getxy(param1);
         var _loc4_:Object = getxy(param2);
         return Math.atan2(_loc4_.y - _loc3_.y,_loc4_.x - _loc3_.x);
      }
      
      public static function removeAllChildren(param1:DisplayObjectContainer) : void
      {
         while(Boolean(param1) && param1.numChildren > 0)
         {
            param1.removeChildAt(0);
         }
      }
      
      public static function setPositionInCoordinateSpace(param1:DisplayObject, param2:Number, param3:Number, param4:DisplayObjectContainer) : void
      {
         var _loc5_:Point = new Point(param2,param3);
         var _loc6_:Point = param4.localToGlobal(_loc5_);
         var _loc7_:Point = param1.parent.globalToLocal(_loc6_);
         param1.x = _loc7_.x;
         param1.y = _loc7_.y;
      }
   }
}

