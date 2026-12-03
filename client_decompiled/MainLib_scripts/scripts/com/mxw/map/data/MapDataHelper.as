package com.mxw.map.data
{
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.map.Map;
   import com.mxw.map.path.PathHelper;
   import flash.geom.Point;
   
   public class MapDataHelper
   {
      
      protected var _mapData:MapData;
      
      public function MapDataHelper(param1:MapData)
      {
         super();
         this._mapData = param1;
      }
      
      public function getContinuousFootholds(param1:Foothold) : Array
      {
         return [];
      }
      
      protected function getProject(param1:Object, param2:Foothold) : Object
      {
         var _loc3_:Object = param2.getPointByX(param1.x);
         var _loc4_:int = Math.abs(param1.y - _loc3_.y);
         return {
            "inter":_loc3_,
            "distance":_loc4_,
            "position":param1,
            "foothold":param2
         };
      }
      
      public function getRushPositionInfo(param1:Object, param2:Foothold, param3:int, param4:int) : Object
      {
         var _loc7_:Foothold = null;
         var _loc5_:Foothold = param2;
         var _loc6_:Object = {
            "x":param1.x,
            "y":param1.y
         };
         var _loc8_:MapData = Map.getInstance().data;
         var _loc9_:int = _loc8_.rightWall.x1 - 20;
         var _loc10_:int = _loc8_.leftWall.x1 + 20;
         if(!_loc5_)
         {
            return null;
         }
         while(_loc5_)
         {
            if(param3 == Direction.RIGHT)
            {
               if(_loc5_.x2 >= param1.x + param4)
               {
                  _loc6_.x = param1.x + param4;
                  _loc6_.x = _loc6_.x > _loc9_ ? _loc9_ : _loc6_.x;
                  _loc6_.y = _loc5_.y1 + _loc5_.slope * (_loc6_.x - _loc5_.x1);
               }
               else
               {
                  _loc7_ = this._mapData.footholds[_loc5_.next] as Foothold;
                  if((Boolean(_loc7_)) && !_loc7_.isVertical)
                  {
                     _loc5_ = _loc7_;
                     continue;
                  }
                  _loc6_.x = _loc5_.x2 - 1;
                  _loc6_.x = _loc6_.x > _loc9_ ? _loc9_ : _loc6_.x;
                  _loc6_.y = _loc5_.y2;
               }
               break;
            }
            if(param3 == Direction.LEFT)
            {
               if(_loc5_.x1 <= param1.x - param4)
               {
                  _loc6_.x = param1.x - param4;
                  _loc6_.x = _loc6_.x < _loc10_ ? _loc10_ : _loc6_.x;
                  _loc6_.y = _loc5_.y2 - _loc5_.slope * (_loc5_.x2 - _loc6_.x);
               }
               else
               {
                  _loc7_ = this._mapData.footholds[_loc5_.prev] as Foothold;
                  if((Boolean(_loc7_)) && !_loc7_.isVertical)
                  {
                     _loc5_ = _loc7_;
                     continue;
                  }
                  _loc6_.x = _loc5_.x1 + 1;
                  _loc6_.x = _loc6_.x < _loc10_ ? _loc10_ : _loc6_.x;
                  _loc6_.y = _loc5_.y1;
               }
               break;
            }
         }
         if(!_loc6_ || !_loc5_)
         {
            return null;
         }
         return {
            "position":_loc6_,
            "foothold":_loc5_
         };
      }
      
      public function getPointOnFootholdBelow(param1:Point) : Point
      {
         var _loc2_:Array = this._mapData.footholds;
         var _loc3_:Array = PathHelper.getFootholdBelow(_loc2_,param1);
         return _loc3_[1] as Point;
      }
      
      protected function getLowestFootholdByX(param1:int) : Foothold
      {
         var _loc2_:Array = this._mapData.lowest;
         return PathHelper.getLowestFoothold(_loc2_,new Point(param1,0));
      }
      
      public function getFootholdBelow(param1:Point) : Foothold
      {
         var _loc2_:Array = this._mapData.footholds;
         var _loc3_:Array = PathHelper.getFootholdBelow(_loc2_,param1);
         return _loc3_[0] as Foothold;
      }
      
      public function getLowestYByX(param1:Number) : int
      {
         var _loc2_:Foothold = this.getLowestFootholdByX(param1);
         return int(_loc2_.getPointByX(param1).y);
      }
      
      protected function getFootholdsByX(param1:int) : Array
      {
         var _loc4_:Foothold = null;
         var _loc2_:Array = [];
         var _loc3_:Array = this._mapData.footholds;
         for each(_loc4_ in _loc3_)
         {
            if(param1 > _loc4_.x1 && param1 < _loc4_.x2)
            {
               _loc2_.push(_loc4_);
            }
         }
         return _loc2_;
      }
      
      public function getFootholdById(param1:int) : Foothold
      {
         return null;
      }
      
      public function getTeleportPositionInfo(param1:Object, param2:int, param3:int) : Object
      {
         var _loc4_:int = int(param1.x);
         var _loc5_:int = int(param1.y);
         switch(param2)
         {
            case Direction.LEFT:
               _loc4_ -= param3;
               break;
            case Direction.RIGHT:
               _loc4_ += param3;
               break;
            case Direction.UP:
               _loc5_ -= param3;
               break;
            case Direction.DOWN:
               _loc5_ += param3;
         }
         var _loc6_:Object = {
            "x":_loc4_,
            "y":_loc5_
         };
         var _loc7_:Array = this.getFootholdsByX(_loc4_);
         return this.getNearestFoothold(_loc7_,_loc6_);
      }
      
      protected function getNearestFoothold(param1:Array, param2:Object) : Object
      {
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:Foothold = null;
         var _loc3_:Object = null;
         var _loc4_:int = 1000;
         for each(_loc7_ in param1)
         {
            _loc6_ = this.getProject(param2,_loc7_);
            _loc5_ = int(_loc6_.distance);
            if(_loc5_ < _loc4_)
            {
               _loc4_ = _loc5_;
               _loc3_ = _loc6_;
            }
         }
         return _loc3_;
      }
   }
}

