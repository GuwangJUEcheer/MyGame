package com.mxw.map.path
{
   import com.mxw.map.data.Foothold;
   import com.mxw.map.data.MapData;
   import flash.geom.Point;
   
   public class PathFinder implements IPathData
   {
      
      private var _mapData:MapData;
      
      private var _bodyholds:Array;
      
      private var _adjMap:Array;
      
      public function PathFinder(param1:MapData)
      {
         super();
         this._mapData = param1;
         this.initBodyholdArray();
         this.initAdjacentMap();
      }
      
      public function getData(param1:int, param2:int) : *
      {
         return this.getJoints(param1,param2);
      }
      
      private function findNearestJoint(param1:Array, param2:String, param3:Point) : Joint
      {
         var _loc5_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc4_:Joint = null;
         if(param1.length > 0 && param1[0].method == Joint.JUMP_DOWN)
         {
            _loc5_ = param1.length / 2;
            _loc4_ = param1[_loc5_];
         }
         else
         {
            _loc5_ = 0;
            while(_loc5_ < param1.length)
            {
               _loc7_ = this.distance(param1[_loc5_][param2],param3);
               if(_loc4_ == null || _loc7_ < _loc6_)
               {
                  _loc4_ = param1[_loc5_];
                  _loc6_ = _loc7_;
               }
               _loc5_++;
            }
         }
         return _loc4_;
      }
      
      private function initAdjacentMap() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc3_:int = int(this._bodyholds.length);
         this._adjMap = [];
         _loc1_ = 0;
         while(_loc1_ < _loc3_)
         {
            _loc4_ = "";
            _loc2_ = 0;
            while(_loc2_ < _loc3_)
            {
               _loc5_ = null;
               if(_loc1_ != _loc2_)
               {
                  _loc5_ = Joint.makeJoints(this,this._bodyholds[_loc1_],this._bodyholds[_loc2_]);
                  if(_loc5_.length == 0)
                  {
                     _loc5_ = null;
                  }
               }
               this._adjMap[_loc1_ * _loc3_ + _loc2_] = _loc5_;
               _loc4_ += _loc5_ == null ? 0 : _loc5_[0].method;
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      public function get mapData() : MapData
      {
         return this._mapData;
      }
      
      private function initBodyholdArray() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Bodyhold = null;
         var _loc3_:Foothold = null;
         this._bodyholds = [];
         _loc1_ = 0;
         while(_loc1_ < this._mapData.footholds.length)
         {
            _loc3_ = this._mapData.footholds[_loc1_];
            if(_loc3_ != null && _loc3_.x1 != _loc3_.x2)
            {
               _loc2_ = new Bodyhold([_loc3_]);
               _loc2_.index = this._bodyholds.length;
               this._bodyholds.push(_loc2_);
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this._mapData.ladderRopes.length)
         {
            if(this._mapData.ladderRopes[_loc1_] != null)
            {
               _loc2_ = new Bodyhold(this._mapData.ladderRopes[_loc1_]);
               _loc2_.index = this._bodyholds.length;
               this._bodyholds.push(_loc2_);
            }
            _loc1_++;
         }
      }
      
      public function get bodyholds() : Array
      {
         return this._bodyholds;
      }
      
      private function distance(param1:Point, param2:Point) : Number
      {
         return (param1.x - param2.x) * (param1.x - param2.x) + (param1.y - param2.y) * (param1.y - param2.y);
      }
      
      public function getSize() : int
      {
         return this._bodyholds.length;
      }
      
      private function getBodyholdByPosition(param1:Point) : Bodyhold
      {
         return PathHelper.getBodyholdBelow(this,param1);
      }
      
      public function getPath(param1:Point, param2:Point) : Array
      {
         var _loc7_:int = 0;
         var _loc8_:Joint = null;
         var _loc3_:Bodyhold = this.getBodyholdByPosition(new Point(param1.x,param1.y - 5));
         var _loc4_:Bodyhold = this.getBodyholdByPosition(param2);
         if(_loc4_ == null)
         {
            _loc4_ = PathHelper.getBodyholdAbove(this,param2);
         }
         if(_loc3_ == null || _loc4_ == null)
         {
            return [];
         }
         var _loc5_:PathAlgorithm = new PathAlgorithm(this);
         var _loc6_:Array = _loc5_.getPath(_loc3_.index,_loc4_.index);
         if(_loc4_.index == _loc3_.index || _loc6_.length > 0)
         {
            param2.y = PathHelper.calcY(_loc4_.x1,_loc4_.y1,_loc4_.x2,_loc4_.y2,param2.x);
            _loc6_.push(param2);
         }
         if(_loc6_.length > 1)
         {
            _loc6_[0] = this.findNearestJoint(_loc6_[0],"fromPosition",param1);
            _loc7_ = 1;
            while(_loc7_ < _loc6_.length - 1)
            {
               if(_loc7_ == _loc6_.length - 2)
               {
                  _loc6_[_loc7_] = this.findNearestJoint(_loc6_[_loc7_],"toPosition",param2);
               }
               else
               {
                  _loc6_[_loc7_] = this.findNearestJoint(_loc6_[_loc7_],"fromPosition",_loc6_[_loc7_ - 1].toPosition);
               }
               _loc7_++;
            }
         }
         _loc7_ = 0;
         while(_loc7_ < _loc6_.length - 1)
         {
            _loc8_ = _loc6_[_loc7_] as Joint;
            _loc7_++;
         }
         return _loc6_;
      }
      
      private function getJoints(param1:int, param2:int) : Array
      {
         var _loc3_:int = int(this._bodyholds.length);
         return this._adjMap[param1 * _loc3_ + param2];
      }
   }
}

