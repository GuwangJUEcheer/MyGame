package com.mxw.map.data
{
   import com.mxw.map.MapTool;
   
   public class MapTile
   {
      
      public var no:int;
      
      public var index:int;
      
      public var zM:int;
      
      public var groupIndex:int;
      
      public var tS:String;
      
      public var origin:Object;
      
      public var footholdPoints:Array;
      
      public var x:int;
      
      public var y:int;
      
      public var z:int;
      
      public var u:String;
      
      public function MapTile()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : MapTile
      {
         var _loc3_:String = null;
         var _loc2_:MapTile = new MapTile();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
      
      public function readRawInfo() : void
      {
         var _loc2_:Object = null;
         var _loc1_:Object = MapTool.getTileObject(this.tS,this.u,this.no);
         this.footholdPoints = [];
         if(_loc1_)
         {
            for each(_loc2_ in _loc1_.foothold)
            {
               this.footholdPoints.push(_loc2_);
            }
         }
         this.z = _loc1_.z;
         this.origin = _loc1_.origin;
      }
      
      public function getFoothold() : Foothold
      {
         var _loc1_:Foothold = null;
         switch(this.u)
         {
            case "edU":
         }
         return _loc1_;
      }
   }
}

