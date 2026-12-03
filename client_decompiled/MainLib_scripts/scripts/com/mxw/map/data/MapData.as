package com.mxw.map.data
{
   import com.mxw.uifl.utils.TraceUtil;
   import flash.utils.Dictionary;
   
   public class MapData
   {
      
      public static var dicMapIdToMapdata:Dictionary = new Dictionary();
      
      public var idGetData:int;
      
      public var rightWall:Foothold;
      
      public var portals:Array = [];
      
      public var verticalFootholds:Array = [];
      
      public var objects:Array = [];
      
      public var id:int;
      
      public var tiles:Array = [];
      
      public var info:MapInfo;
      
      public var npcs:Array = [];
      
      public var helper:MapDataHelper;
      
      public var tips:Object = {};
      
      public var lowest:Array;
      
      public var footholdsDict:Object = {};
      
      public var ladderRopes:Array = [];
      
      public var minX:int = 1000000;
      
      public var groups:Array = [];
      
      public var footholds:Array = [];
      
      public var backs:Object = {};
      
      public var leftWall:Foothold;
      
      public var horizentalFootholds:Array = [];
      
      public var maxX:int = -1000000;
      
      public var lifes:Object = {};
      
      public var mobs:Array = [];
      
      public function MapData()
      {
         super();
         this.helper = new MapDataHelper(this);
      }
      
      private static function aContains(param1:Object, param2:Object) : Boolean
      {
         var _loc3_:Number = Math.min(param1.x0,param1.x1);
         var _loc4_:Number = Math.max(param1.x0,param1.x1);
         var _loc5_:Number = Math.min(param2.x0,param2.x1);
         var _loc6_:Number = Math.max(param2.x0,param2.x1);
         return _loc5_ >= _loc3_ && _loc6_ <= _loc4_;
      }
      
      public static function fromObjOnlyPortal(param1:Object, param2:int, param3:int = -1) : MapData
      {
         var _loc4_:MapData = new MapData();
         _loc4_.initializePortal(param1,param2,param3);
         return _loc4_;
      }
      
      public static function processFootholds(param1:Array) : Array
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc7_:Boolean = false;
         var _loc8_:Foothold = null;
         var _loc9_:Object = null;
         var _loc10_:Array = null;
         var _loc4_:Array = [];
         var _loc5_:Array = [];
         var _loc6_:Array = [];
         _loc4_ = _loc4_.concat(param1);
         _loc4_.sort(MapData.compareFh);
         _loc2_ = 0;
         while(_loc2_ < _loc4_.length)
         {
            if(_loc4_[_loc2_])
            {
               _loc8_ = _loc4_[_loc2_];
               if(!_loc8_.isVertical)
               {
                  _loc7_ = true;
                  _loc9_ = {
                     "x0":_loc8_.x1,
                     "x1":_loc8_.x2
                  };
                  _loc3_ = 0;
                  while(_loc3_ < _loc6_.length)
                  {
                     if(aContains(_loc6_[_loc3_],_loc9_))
                     {
                        _loc7_ = false;
                        break;
                     }
                     _loc3_++;
                  }
                  if(_loc7_)
                  {
                     _loc5_.push(_loc8_);
                  }
                  _loc10_ = [];
                  _loc3_ = 0;
                  while(_loc3_ < _loc6_.length)
                  {
                     if(overlap(_loc6_[_loc3_],_loc9_))
                     {
                        _loc9_ = mergeRange(_loc6_[_loc3_],_loc9_);
                     }
                     else
                     {
                        _loc10_.push(_loc6_[_loc3_]);
                     }
                     _loc3_++;
                  }
                  _loc10_.push(_loc9_);
                  _loc6_ = _loc10_;
               }
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < _loc5_.length)
         {
            _loc8_ = _loc5_[_loc2_];
            _loc8_.isBottom = true;
            _loc2_++;
         }
         return _loc5_;
      }
      
      private static function compareFh(param1:Foothold, param2:Foothold) : int
      {
         var _loc3_:Number = Math.max(param1.y1,param1.y2);
         var _loc4_:Number = Math.max(param2.y1,param2.y2);
         var _loc5_:Number = Math.min(param1.x1,param1.x2);
         var _loc6_:Number = Math.min(param2.x1,param2.x2);
         if(_loc3_ < _loc4_)
         {
            return 1;
         }
         if(_loc3_ > _loc4_)
         {
            return -1;
         }
         if(_loc5_ < _loc6_)
         {
            return -1;
         }
         if(_loc5_ > _loc6_)
         {
            return 1;
         }
         return 0;
      }
      
      public static function fromObject(param1:Object, param2:int, param3:int = -1) : MapData
      {
         if(dicMapIdToMapdata[param2])
         {
            return dicMapIdToMapdata[param2];
         }
         var _loc4_:MapData = new MapData();
         _loc4_.initialize(param1,param2,param3);
         dicMapIdToMapdata[param2] = _loc4_;
         return _loc4_;
      }
      
      private static function mergeRange(param1:Object, param2:Object) : Object
      {
         var _loc3_:Number = Math.min(param1.x0,param1.x1);
         var _loc4_:Number = Math.max(param1.x0,param1.x1);
         var _loc5_:Number = Math.min(param2.x0,param2.x1);
         var _loc6_:Number = Math.max(param2.x0,param2.x1);
         return {
            "x0":Math.min(_loc3_,_loc5_),
            "x1":Math.max(_loc4_,_loc6_)
         };
      }
      
      private static function overlap(param1:Object, param2:Object) : Boolean
      {
         var _loc3_:Number = Math.min(param1.x0,param1.x1);
         var _loc4_:Number = Math.max(param1.x0,param1.x1);
         var _loc5_:Number = Math.min(param2.x0,param2.x1);
         var _loc6_:Number = Math.max(param2.x0,param2.x1);
         return _loc3_ >= _loc5_ && _loc3_ <= _loc6_ || _loc4_ >= _loc5_ && _loc4_ <= _loc6_ || _loc5_ >= _loc3_ && _loc5_ <= _loc4_ || _loc6_ >= _loc3_ && _loc6_ <= _loc4_;
      }
      
      private function readInfoFromObject(param1:Object) : void
      {
         this.info = MapInfo.fromObject(param1);
      }
      
      private function readBackFromObject(param1:Object) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in param1)
         {
            this.backs[_loc2_] = Back.fromObject(param1[_loc2_]);
         }
      }
      
      private function initialize(param1:Object, param2:int, param3:int = -1) : void
      {
         this.id = param2;
         this.idGetData = this.id;
         if(param3 != -1)
         {
            this.idGetData = param3;
         }
         this.readInfoFromObject(param1.info);
         this.readFootholdFromObject(param1.foothold);
         this.readLadderRopeFromObject(param1.ladderRope);
         this.readPortalFromObject(param1.portal);
         this.readGroupFromObject(param1);
         this.readBackFromObject(param1.back);
         this.readLifeFromObject(param1.life);
         this.readToolTipFromObject(param1.ToolTip);
      }
      
      private function readLadderRopeFromObject(param1:Object) : void
      {
         var _loc2_:Object = null;
         for each(_loc2_ in param1)
         {
            this.ladderRopes.push(LadderRope.fromObject(_loc2_));
         }
      }
      
      private function initializePortal(param1:Object, param2:int, param3:int = -1) : void
      {
         this.id = param2;
         this.idGetData = this.id;
         if(param3 != -1)
         {
            this.idGetData = param3;
         }
         this.readPortalFromObject(param1.portal);
      }
      
      public function getPortalsByFilter(param1:Object) : Array
      {
         var _loc3_:Portal = null;
         var _loc4_:Boolean = false;
         var _loc5_:String = null;
         var _loc2_:Array = [];
         for each(_loc3_ in this.portals)
         {
            _loc4_ = true;
            for(_loc5_ in param1)
            {
               if(param1[_loc5_] != _loc3_[_loc5_])
               {
                  _loc4_ = false;
                  break;
               }
            }
            if(_loc4_)
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      public function getPortalByFilter(param1:Object) : Portal
      {
         var _loc2_:Portal = null;
         var _loc3_:Boolean = false;
         var _loc4_:String = null;
         for each(_loc2_ in this.portals)
         {
            _loc3_ = true;
            for(_loc4_ in param1)
            {
               if(param1[_loc4_] != _loc2_[_loc4_])
               {
                  _loc3_ = false;
                  break;
               }
            }
            if(_loc3_)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function get rightUsefulY() : Number
      {
         return this.rightWall.x1;
      }
      
      private function readPortalFromObject(param1:Object) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in param1)
         {
            this.portals.push(Portal.fromObject(_loc2_,param1[_loc2_]));
         }
      }
      
      private function readTilesAndObjectsFormGroup(param1:Group) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in param1.tiles)
         {
            this.tiles.push(param1.tiles[_loc2_]);
         }
         for(_loc2_ in param1.objects)
         {
            this.objects.push(param1.objects[_loc2_]);
         }
      }
      
      public function getRenderByFoothold(param1:Foothold) : *
      {
      }
      
      private function readFootholdFromObject(param1:Object) : void
      {
         var _loc2_:Foothold = null;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:Foothold = null;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc3_:Array = [];
         for(_loc4_ in param1)
         {
            this.footholdsDict[_loc4_] = {};
            for(_loc9_ in param1[_loc4_])
            {
               this.footholdsDict[_loc4_][_loc9_] = {};
               for(_loc10_ in param1[_loc4_][_loc9_])
               {
                  _loc2_ = Foothold.fromObject(param1[_loc4_][_loc9_][_loc10_]);
                  _loc2_.index1 = parseInt(_loc4_);
                  _loc2_.index2 = parseInt(_loc9_);
                  _loc2_.id = parseInt(_loc10_);
                  this.footholds[_loc2_.id] = _loc2_;
                  _loc3_.push(_loc2_);
                  this.footholdsDict[_loc4_][_loc9_][_loc2_.id] = _loc2_;
                  this.minX = Math.min(this.minX,_loc2_.x1,_loc2_.x2);
                  this.maxX = Math.max(this.maxX,_loc2_.x1,_loc2_.x2);
               }
            }
         }
         this.leftWall = Foothold.fromObject({
            "x1":this.minX + 15,
            "y1":-5000,
            "x2":this.minX + 15,
            "y2":5000
         });
         this.rightWall = Foothold.fromObject({
            "x1":this.maxX - 15,
            "y1":5000,
            "x2":this.maxX - 15,
            "y2":-5000
         });
         this.lowest = processFootholds(this.footholds);
         _loc5_ = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc11_ = _loc3_[_loc5_] as Foothold;
            if(_loc11_.isVertical)
            {
               this.verticalFootholds.push(_loc11_);
            }
            else
            {
               this.horizentalFootholds.push(_loc11_);
            }
            _loc5_++;
         }
         this.verticalFootholds.sortOn("x1",Array.NUMERIC);
         this.horizentalFootholds.sortOn("y1",Array.NUMERIC);
         var _loc6_:int = 1;
         var _loc7_:int = 0;
         var _loc8_:int = int(_loc3_.length);
         while(_loc7_ < _loc8_)
         {
            _loc2_ = _loc3_[_loc7_] as Foothold;
            if(_loc2_.floor == 0)
            {
               _loc2_.floor = _loc6_;
               _loc12_ = _loc2_.id;
               _loc13_ = 0;
               while(_loc2_.next != 0)
               {
                  _loc13_++;
                  _loc2_ = this.footholds[_loc2_.next];
                  if(_loc2_.id == _loc12_)
                  {
                     break;
                  }
                  _loc2_.floor = _loc6_;
                  if(_loc13_ > 10000)
                  {
                     throw Error("dead loop");
                  }
               }
               if(_loc2_.id != _loc12_)
               {
                  _loc14_ = 0;
                  while(_loc2_.prev != 0)
                  {
                     _loc14_++;
                     _loc2_ = this.footholds[_loc2_.prev];
                     if(_loc2_.id == _loc12_)
                     {
                        break;
                     }
                     _loc2_.floor = _loc6_;
                     if(_loc14_ > 10000)
                     {
                        throw Error("dead loop");
                     }
                  }
               }
               _loc6_++;
            }
            _loc7_++;
         }
         _loc7_ = 0;
         _loc8_ = int(_loc3_.length);
         while(_loc7_ < _loc8_)
         {
            _loc2_ = _loc3_[_loc7_] as Foothold;
            _loc7_++;
         }
      }
      
      private function readToolTipFromObject(param1:Object) : void
      {
         var _loc2_:MapTip = null;
         var _loc3_:String = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         for(_loc3_ in param1)
         {
            if(_loc3_.indexOf("char") == -1)
            {
               _loc2_ = MapTip.fromObject(param1[_loc3_]);
               _loc2_.mapId = this.idGetData;
               _loc2_.index = parseInt(_loc3_);
               this.tips[_loc3_] = _loc2_;
            }
         }
         for(_loc3_ in param1)
         {
            if(_loc3_.indexOf("char") != -1)
            {
               _loc4_ = param1[_loc3_];
               _loc5_ = parseInt(_loc3_.replace("char",""));
               _loc2_ = this.tips[_loc5_];
               _loc2_.readChar(_loc4_);
            }
         }
      }
      
      private function readLifeFromObject(param1:Object) : void
      {
         var _loc2_:Life = null;
         var _loc3_:String = null;
         for(_loc3_ in param1)
         {
            _loc2_ = Life.fromObject(param1[_loc3_]);
            this.lifes[_loc3_] = _loc2_;
            if(_loc2_.type == "n")
            {
               this.npcs.push(_loc2_);
            }
            else
            {
               this.mobs.push(_loc2_);
            }
         }
      }
      
      private function readGroupFromObject(param1:Object) : void
      {
         var group:Group = null;
         var obj:Object = param1;
         var i:int = 0;
         while(i <= 7)
         {
            try
            {
               group = Group.fromObject(obj[i],i);
            }
            catch(error:Error)
            {
               TraceUtil.debugTrace("有问题的地图是" + id);
            }
            this.groups.push(group);
            this.readTilesAndObjectsFormGroup(group);
            i++;
         }
      }
      
      public function get leftUsefulX() : Number
      {
         return this.leftWall.x1;
      }
   }
}

