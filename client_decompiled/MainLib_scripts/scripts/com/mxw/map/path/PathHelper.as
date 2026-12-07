package com.mxw.map.path
{
   import com.mxw.map.data.Foothold;
   import flash.geom.Point;
   
   public class PathHelper
   {
      
      public function PathHelper()
      {
         super();
      }
      
      public static function getBodyholdBelow(param1:PathFinder, param2:Point) : Bodyhold
      {
         var _loc3_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc4_:Bodyhold = null;
         var _loc5_:Bodyhold = null;
         _loc3_ = 0;
         while(_loc3_ < param1.bodyholds.length)
         {
            _loc4_ = param1.bodyholds[_loc3_] as Bodyhold;
            if(_loc4_.x1 <= param2.x && param2.x <= _loc4_.x2 && _loc4_.x1 != _loc4_.x2)
            {
               _loc7_ = calcY(_loc4_.x1,_loc4_.y1,_loc4_.x2,_loc4_.y2,param2.x);
               if(_loc7_ >= param2.y)
               {
                  if(_loc5_ == null || _loc7_ < _loc6_)
                  {
                     _loc5_ = _loc4_;
                     _loc6_ = _loc7_;
                  }
               }
            }
            _loc3_++;
         }
         return _loc5_;
      }
      
      public static function calcY(param1:int, param2:int, param3:int, param4:int, param5:int) : Number
      {
         return (param5 - param1) * (param4 - param2) * 1 / (param3 - param1) + param2;
      }
      
      public static function getLowestFoothold(param1:Array, param2:Point) : Foothold
      {
         var _loc3_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc4_:Foothold = null;
         var _loc5_:Foothold = null;
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_];
            if(_loc4_.x1 <= param2.x && param2.x <= _loc4_.x2 && _loc4_.x1 != _loc4_.x2)
            {
               _loc7_ = calcY(_loc4_.x1,_loc4_.y1,_loc4_.x2,_loc4_.y2,param2.x);
               if(_loc7_ >= param2.y)
               {
                  if(_loc5_ == null || _loc7_ > _loc6_)
                  {
                     _loc5_ = _loc4_;
                     _loc6_ = _loc7_;
                  }
               }
            }
            _loc3_++;
         }
         return _loc5_;
      }
      
      public static function getBodyholdAbove(param1:PathFinder, param2:Point) : Bodyhold
      {
         var _loc3_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc4_:Bodyhold = null;
         var _loc5_:Bodyhold = null;
         _loc3_ = 0;
         while(_loc3_ < param1.bodyholds.length)
         {
            _loc4_ = param1.bodyholds[_loc3_] as Bodyhold;
            if(_loc4_.x1 <= param2.x && param2.x <= _loc4_.x2 && _loc4_.x1 != _loc4_.x2)
            {
               _loc7_ = calcY(_loc4_.x1,_loc4_.y1,_loc4_.x2,_loc4_.y2,param2.x);
               if(_loc7_ <= param2.y)
               {
                  if(_loc5_ == null || _loc7_ > _loc6_)
                  {
                     _loc5_ = _loc4_;
                     _loc6_ = _loc7_;
                  }
               }
            }
            _loc3_++;
         }
         return _loc5_;
      }
      
      public static function getPoint(param1:int, param2:int, param3:int, param4:int, param5:Number) : Point
      {
         var _loc6_:Number = (param3 - param1) * param5 + param1;
         var _loc7_:Number = (param4 - param2) * (_loc6_ - param1) / (param3 - param1) + param2;
         return new Point(_loc6_,_loc7_);
      }
      
      public static function getFootholdBelow(param1:Array, param2:Point) : Array
      {
         var _loc3_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc4_:Foothold = null;
         var _loc5_:Foothold = null;
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_];
            if(_loc4_)
            {
               if(_loc4_.x1 <= param2.x && param2.x <= _loc4_.x2 && _loc4_.x1 != _loc4_.x2)
               {
                  _loc7_ = calcY(_loc4_.x1,_loc4_.y1,_loc4_.x2,_loc4_.y2,param2.x);
                  if(_loc7_ >= param2.y)
                  {
                     if(_loc5_ == null || _loc7_ < _loc6_)
                     {
                        _loc5_ = _loc4_;
                        _loc6_ = _loc7_;
                     }
                  }
               }
            }
            _loc3_++;
         }
         if(_loc5_ == null)
         {
            return [_loc5_,param2];
         }
         return [_loc5_,new Point(param2.x,_loc6_)];
      }
   }
}

