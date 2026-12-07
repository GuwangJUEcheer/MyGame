package com.mxw.map.data
{
   public class Group
   {
      
      public var index:int;
      
      public var objects:Object;
      
      public var tiles:Object;
      
      public var info:GroupInfo;
      
      public function Group(param1:Object, param2:int)
      {
         super();
         param2 = param2;
         this.objects = {};
         this.tiles = {};
         this.info = GroupInfo.fromObject(param1.info);
         this.readObjects(param1.obj);
         this.readTiles(param1.tile);
      }
      
      public static function fromObject(param1:Object, param2:int) : Group
      {
         return new Group(param1,param2);
      }
      
      private function readObjects(param1:Object) : void
      {
         var _loc2_:MapObject = null;
         var _loc3_:String = null;
         for(_loc3_ in param1)
         {
            _loc2_ = MapObject.fromObject(param1[_loc3_]);
            _loc2_.index = parseInt(_loc3_);
            _loc2_.groupIndex = this.index;
            this.objects[_loc3_] = _loc2_;
         }
      }
      
      private function readTiles(param1:Object) : void
      {
         var _loc2_:MapTile = null;
         var _loc3_:String = null;
         for(_loc3_ in param1)
         {
            _loc2_ = MapTile.fromObject(param1[_loc3_]);
            _loc2_.tS = this.info.tS;
            _loc2_.readRawInfo();
            _loc2_.index = parseInt(_loc3_);
            _loc2_.groupIndex = this.index;
            this.tiles[_loc3_] = _loc2_;
         }
      }
   }
}

