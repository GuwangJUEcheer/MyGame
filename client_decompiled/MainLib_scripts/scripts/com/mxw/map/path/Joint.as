package com.mxw.map.path
{
   import com.mxw.common.gameCommon.Physics;
   import flash.geom.Point;
   
   public class Joint
   {
      
      public static const NONE:int = 0;
      
      public static const WALK_RIGHT:int = 1;
      
      public static const WALK_LEFT:int = 2;
      
      public static const JUMP_RIGHT:int = 3;
      
      public static const JUMP_LEFT:int = 4;
      
      public static const JUMP_UP:int = 5;
      
      public static const JUMP_DOWN:int = 6;
      
      public static const CLIMB_UP:int = 7;
      
      public static const CLIMB_DOWN:int = 8;
      
      public static const jumpLength:Number = 104;
      
      private var _method:int;
      
      private var _toPosition:Point;
      
      private var _from:Bodyhold;
      
      private var _fromPosition:Point;
      
      private var _to:Bodyhold;
      
      public function Joint(param1:Bodyhold, param2:Bodyhold)
      {
         super();
         this._from = param1;
         this._to = param2;
         this._method = NONE;
      }
      
      private static function calcTime(param1:Number) : Number
      {
         var _loc2_:Number = -Physics.JUMP_SPEED;
         var _loc3_:Number = Physics.FALL_SPEED;
         var _loc4_:Number = Physics.GRAVITY_ACC;
         var _loc5_:Number = 2 * param1 * _loc4_ + _loc2_ * _loc2_;
         if(_loc5_ < 0)
         {
            return -1;
         }
         var _loc6_:Number = -_loc2_ / _loc4_ + Math.sqrt(_loc5_) / _loc4_;
         var _loc7_:Number = (_loc3_ - _loc2_) / _loc4_;
         if(_loc6_ < _loc7_)
         {
            return _loc6_;
         }
         var _loc8_:Number = 2 * -_loc2_ / _loc4_;
         var _loc9_:Number = -_loc2_ * (_loc7_ - _loc8_) + 0.5 * _loc4_ * (_loc7_ - _loc8_) * (_loc7_ - _loc8_);
         var _loc10_:Number = (param1 - _loc9_) / _loc3_;
         return _loc7_ + _loc10_;
      }
      
      private static function checkBlocked(param1:PathFinder, param2:Bodyhold, param3:Number, param4:Number, param5:Number) : Boolean
      {
         var _loc6_:int = 0;
         var _loc7_:Bodyhold = null;
         var _loc8_:Number = NaN;
         _loc6_ = 0;
         while(_loc6_ < param1.bodyholds.length)
         {
            _loc7_ = param1.bodyholds[_loc6_] as Bodyhold;
            if(!(_loc7_.type == Bodyhold.LADDERROPE || _loc6_ == param2.index))
            {
               if(_loc7_.x1 <= param3 && param3 <= _loc7_.x2)
               {
                  _loc8_ = PathHelper.calcY(_loc7_.x1,_loc7_.y1,_loc7_.x2,_loc7_.y2,param3);
                  if(_loc8_ > param4 && _loc8_ < param5)
                  {
                     break;
                  }
               }
            }
            _loc6_++;
         }
         if(_loc6_ == param1.bodyholds.length)
         {
            return false;
         }
         return true;
      }
      
      private static function checkBlockedByVLine(param1:PathFinder, param2:Point, param3:Point) : Boolean
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc9_:Bodyhold = null;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:Number = NaN;
         param2 = new Point(param2.x,param2.y - 10);
         param3 = new Point(param3.x,param3.y - 10);
         if(param2.x == param3.x)
         {
            return false;
         }
         if(param2.x < param3.x)
         {
            _loc4_ = param2.x;
            _loc5_ = param2.y;
            _loc6_ = param3.x;
            _loc7_ = param3.y;
         }
         else
         {
            _loc4_ = param3.x;
            _loc5_ = param3.y;
            _loc6_ = param2.x;
            _loc7_ = param2.y;
         }
         var _loc8_:int = 0;
         while(_loc8_ < param1.bodyholds.length)
         {
            _loc9_ = param1.bodyholds[_loc8_] as Bodyhold;
            if(_loc9_.type != Bodyhold.LADDERROPE)
            {
               if(_loc9_.x1 == _loc9_.x2)
               {
                  _loc10_ = _loc9_.y1 < _loc9_.y2 ? _loc9_.y1 : _loc9_.y2;
                  _loc11_ = _loc9_.y1 > _loc9_.y2 ? _loc9_.y1 : _loc9_.y2;
                  if(_loc4_ <= _loc9_.x1 && _loc9_.x1 <= _loc6_)
                  {
                     _loc12_ = PathHelper.calcY(_loc4_,_loc6_,_loc5_,_loc7_,_loc9_.x1);
                     if(_loc10_ <= _loc12_ && _loc12_ <= _loc11_)
                     {
                        return true;
                     }
                  }
               }
            }
            _loc8_++;
         }
         return false;
      }
      
      private static function calcDistX(param1:Number) : Number
      {
         return calcTime(param1) * (Physics.WALK_SPEED + 60);
      }
      
      private static function create(param1:Bodyhold, param2:Bodyhold, param3:int, param4:Point, param5:Point) : Joint
      {
         var _loc6_:Joint = new Joint(param1,param2);
         _loc6_._method = param3;
         _loc6_._fromPosition = param4;
         _loc6_._toPosition = param5;
         return _loc6_;
      }
      
      public static function makeJoints(param1:PathFinder, param2:Bodyhold, param3:Bodyhold) : Array
      {
         var _loc5_:Number = NaN;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Bodyhold = null;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Point = null;
         var _loc13_:Point = null;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc18_:int = 0;
         var _loc19_:Number = NaN;
         var _loc20_:Number = NaN;
         var _loc4_:Array = [];
         if(param2.type == Bodyhold.LADDERROPE)
         {
            if(param3.type == Bodyhold.LADDERROPE)
            {
               return _loc4_;
            }
            if(param2.x1 < param3.x1 || param2.x1 > param3.x2)
            {
               return _loc4_;
            }
            _loc5_ = PathHelper.calcY(param3.x1,param3.y1,param3.x2,param3.y2,param2.x1);
            if(_loc5_ <= param2.y1 && param2.y1 - _loc5_ <= 20 || _loc5_ > param2.y1 && _loc5_ <= param2.y2)
            {
               _loc4_.push(create(param2,param3,CLIMB_UP,new Point(param2.x1,param2.y1 + 2),new Point(param2.x1,_loc5_ - 2)));
            }
            else if(_loc5_ > param2.y2)
            {
               if(!checkBlocked(param1,param3,param2.x1,param2.y2,_loc5_))
               {
                  _loc4_.push(create(param2,param3,CLIMB_DOWN,new Point(param2.x2,param2.y2),new Point(param2.x2,_loc5_ - 2)));
               }
            }
         }
         else if(param3.type == Bodyhold.LADDERROPE)
         {
            if(param2.type == Bodyhold.LADDERROPE)
            {
               return _loc4_;
            }
            if(param2.x1 > param3.x1 || param2.x2 < param3.x1)
            {
               return _loc4_;
            }
            _loc5_ = PathHelper.calcY(param2.x1,param2.y1,param2.x2,param2.y2,param3.x1);
            if(_loc5_ <= param3.y1 && param3.y1 - _loc5_ <= 20 || _loc5_ > param3.y1 && _loc5_ <= param3.y2)
            {
               _loc4_.push(create(param2,param3,CLIMB_DOWN,new Point(param3.x1,_loc5_ - 2),new Point(param3.x1,param3.y1)));
            }
            else if(_loc5_ > param3.y2)
            {
               if(!checkBlocked(param1,param3,param3.x1,param3.y2,_loc5_))
               {
                  _loc4_.push(create(param2,param3,CLIMB_UP,new Point(param3.x2,_loc5_ - 2),new Point(param3.x2,param3.y2 - 2)));
               }
            }
         }
         else if(param2.x1 == param3.x2)
         {
            if(param2.y1 == param3.y2)
            {
               _loc4_.push(create(param2,param3,WALK_LEFT,PathHelper.getPoint(param2.x1,param2.y1,param2.x2,param2.y2,0),PathHelper.getPoint(param3.x1,param3.y1,param3.x2,param3.y2,1)));
            }
            else if(param2.y1 < param3.y2)
            {
               _loc4_.push(create(param2,param3,JUMP_DOWN,PathHelper.getPoint(param2.x1,param2.y1,param2.x2,param2.y2,0),PathHelper.getPoint(param3.x1,param3.y1,param3.x2,param3.y2,1)));
            }
            else if(param2.y1 > param3.y2 && param2.y1 - param3.y2 <= jumpLength)
            {
               _loc4_.push(create(param2,param3,JUMP_LEFT,PathHelper.getPoint(param2.x1,param2.y1,param2.x2,param2.y2,0),PathHelper.getPoint(param3.x1,param3.y1,param3.x2,param3.y2,1)));
            }
         }
         else if(param2.x2 == param3.x1)
         {
            if(param2.y2 == param3.y1)
            {
               _loc4_.push(create(param2,param3,WALK_RIGHT,PathHelper.getPoint(param2.x1,param2.y1,param2.x2,param2.y2,1),PathHelper.getPoint(param3.x1,param3.y1,param3.x2,param3.y2,0)));
            }
            else if(param2.y2 < param3.y1)
            {
               _loc4_.push(create(param2,param3,JUMP_DOWN,PathHelper.getPoint(param2.x1,param2.y1,param2.x2,param2.y2,1),PathHelper.getPoint(param3.x1,param3.y1,param3.x2,param3.y2,0)));
            }
            else if(param2.y2 > param3.y1 && param2.y2 - param3.y1 <= jumpLength)
            {
               _loc4_.push(create(param2,param3,JUMP_RIGHT,PathHelper.getPoint(param2.x1,param2.y1,param2.x2,param2.y2,1),PathHelper.getPoint(param3.x1,param3.y1,param3.x2,param3.y2,0)));
            }
         }
         else if(param2.x1 > param3.x2)
         {
            _loc11_ = calcDistX(param3.y2 - param2.y1);
            if(param2.x1 - param3.x2 <= _loc11_ && param2.x1 - param3.x1 >= _loc11_ && Math.abs(param2.y1 - param3.y2) <= jumpLength)
            {
               _loc12_ = PathHelper.getPoint(param2.x1,param2.y1,param2.x2,param2.y2,0);
               _loc13_ = PathHelper.getPoint(param3.x1,param3.y1,param3.x2,param3.y2,1);
               if(!checkBlockedByVLine(param1,_loc12_,_loc13_))
               {
                  _loc4_.push(create(param2,param3,JUMP_LEFT,_loc12_,_loc13_));
               }
            }
         }
         else if(param2.x2 < param3.x1)
         {
            _loc11_ = calcDistX(param2.y1 - param3.y2);
            if(param3.x1 - param2.x2 <= _loc11_ && param3.x2 - param2.x2 >= _loc11_ && Math.abs(param2.y2 - param3.y1) <= jumpLength)
            {
               _loc12_ = PathHelper.getPoint(param2.x1,param2.y1,param2.x2,param2.y2,1);
               _loc13_ = PathHelper.getPoint(param3.x1,param3.y1,param3.x2,param3.y2,0);
               if(!checkBlockedByVLine(param1,_loc12_,_loc13_))
               {
                  _loc4_.push(create(param2,param3,JUMP_RIGHT,_loc12_,_loc13_));
               }
            }
         }
         else
         {
            _loc14_ = Math.max(param2.x1,param3.x1);
            _loc15_ = Math.min(param2.x2,param3.x2);
            if(_loc14_ > _loc15_)
            {
               return _loc4_;
            }
            _loc16_ = PathHelper.calcY(param2.x1,param2.y1,param2.x2,param2.y2,_loc14_);
            _loc17_ = PathHelper.calcY(param3.x1,param3.y1,param3.x2,param3.y2,_loc14_);
            if(_loc16_ < _loc17_)
            {
               _loc18_ = 5;
               _loc19_ = (_loc15_ - _loc14_) / (_loc18_ + 1);
               _loc20_ = _loc14_ + _loc19_;
               _loc7_ = 0;
               while(_loc7_ < _loc18_)
               {
                  _loc16_ = PathHelper.calcY(param2.x1,param2.y1,param2.x2,param2.y2,_loc20_);
                  _loc17_ = PathHelper.calcY(param3.x1,param3.y1,param3.x2,param3.y2,_loc20_);
                  if(!checkBlocked(param1,param3,_loc20_,_loc16_,_loc17_))
                  {
                     _loc4_.push(create(param2,param3,JUMP_DOWN,new Point(_loc20_,_loc16_),new Point(_loc20_,_loc17_)));
                  }
                  _loc20_ += _loc19_;
                  _loc7_++;
               }
            }
            else if(_loc16_ - _loc17_ <= jumpLength)
            {
               _loc18_ = 5;
               _loc19_ = (_loc15_ - _loc14_) / (_loc18_ + 1);
               _loc20_ = _loc14_ + _loc19_;
               _loc7_ = 0;
               while(_loc7_ < _loc18_)
               {
                  _loc16_ = PathHelper.calcY(param2.x1,param2.y1,param2.x2,param2.y2,_loc20_);
                  _loc17_ = PathHelper.calcY(param3.x1,param3.y1,param3.x2,param3.y2,_loc20_);
                  if(_loc16_ - _loc17_ <= jumpLength)
                  {
                     _loc4_.push(create(param2,param3,JUMP_UP,new Point(_loc20_,_loc16_),new Point(_loc20_,_loc17_)));
                  }
                  _loc20_ += _loc19_;
                  _loc7_++;
               }
            }
         }
         return _loc4_;
      }
      
      public function get method() : int
      {
         return this._method;
      }
      
      public function get fromPosition() : Point
      {
         return this._fromPosition;
      }
      
      public function get toPosition() : Point
      {
         return this._toPosition;
      }
      
      public function get fromBodyhold() : Bodyhold
      {
         return this._from;
      }
      
      public function get toBodyhold() : Bodyhold
      {
         return this._to;
      }
   }
}

