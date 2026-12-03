package com.mxw.map.path
{
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.map.data.MapData;
   import com.mxw.map.data.Portal;
   
   public class MapPathFinder implements IPathData
   {
      
      private static var _instance:MapPathFinder;
      
      private static var _single:Boolean = false;
      
      private var _adjMap:Array = [];
      
      private var _allMaps:Array = [];
      
      public function MapPathFinder(param1:Array)
      {
         super();
         if(_single)
         {
            this._allMaps = param1;
            this.initAdjacentMap();
            return;
         }
         throw Error("Cannot get instance of MapPathFinder by Constructor!");
      }
      
      public static function getInstance() : MapPathFinder
      {
         var _loc1_:Array = null;
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:MapData = null;
         if(_instance == null)
         {
            _single = true;
            _loc1_ = StringTool.getAllMapIds();
            _loc2_ = [];
            for each(_loc3_ in _loc1_)
            {
               _loc4_ = PicTool.getMapObject(_loc3_);
               _loc5_ = Boolean(_loc4_.info) && Boolean(_loc4_.info.link) ? int(_loc4_.info.link) : -1;
               _loc6_ = MapData.fromObjOnlyPortal(_loc4_,_loc3_,_loc5_);
               _loc2_.push(_loc6_);
            }
            _instance = new MapPathFinder(_loc2_);
            _single = false;
         }
         return _instance;
      }
      
      public function getData(param1:int, param2:int) : *
      {
         return this._adjMap[param1][param2];
      }
      
      private function findMapIndexById(param1:int) : int
      {
         var _loc3_:MapData = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._allMaps.length)
         {
            _loc3_ = this._allMaps[_loc2_] as MapData;
            if(_loc3_.id == param1)
            {
               return _loc2_;
            }
            _loc2_++;
         }
         return -1;
      }
      
      private function initAdjacentMap() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:MapData = null;
         var _loc4_:Array = null;
         var _loc5_:Portal = null;
         var _loc6_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this._allMaps.length)
         {
            _loc3_ = this._allMaps[_loc1_] as MapData;
            _loc4_ = _loc3_.getPortalsByFilter({"pt":2});
            this._adjMap[_loc1_] = {};
            _loc2_ = 0;
            while(_loc2_ < _loc4_.length)
            {
               _loc5_ = _loc4_[_loc2_] as Portal;
               _loc6_ = this.findMapIndexById(_loc5_.tm);
               this._adjMap[_loc1_][_loc6_] = new MapJoint(_loc3_.id,_loc5_);
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      public function getPath(param1:int, param2:int) : Array
      {
         var _loc7_:MapJoint = null;
         var _loc3_:int = this.findMapIndexById(param1);
         var _loc4_:int = this.findMapIndexById(param2);
         if(_loc3_ == -1 || _loc4_ == -1)
         {
            return null;
         }
         var _loc5_:PathAlgorithm = new PathAlgorithm(this);
         var _loc6_:Array = _loc5_.getPath(_loc3_,_loc4_);
         if((Boolean(_loc6_)) && _loc6_.length > 0)
         {
            for each(_loc7_ in _loc6_)
            {
               _loc7_.reached = false;
            }
         }
         return _loc6_;
      }
      
      public function getSize() : int
      {
         return this._allMaps.length;
      }
   }
}

