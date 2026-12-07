package com.mxw.game
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   
   public class SwfCal
   {
      
      private static var _instance:SwfCal;
      
      private var swfNamesForTiles:Array = [];
      
      private var swfNamesForObjects:Array = [];
      
      private var swfNamesForNpcs:Array = [];
      
      private var swfNamesForMobs:Array = [];
      
      private var swfNamesForMap:Array = [];
      
      private var swfNamesForSkills:Array = [];
      
      private var _mapData:*;
      
      private var swfNamesForBacks:Array = [];
      
      private var _skillInfoList:Array;
      
      private var swfNamesForLifes:Array = [];
      
      public function SwfCal()
      {
         super();
      }
      
      public static function getInstance() : SwfCal
      {
         if(_instance == null)
         {
            _instance = InstanceManager.createSingletonInstance(SwfCal);
         }
         return _instance;
      }
      
      public function set mapData(param1:*) : void
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc6_:* = undefined;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:* = undefined;
         var _loc10_:Object = null;
         var _loc11_:* = undefined;
         var _loc2_:* = InstanceManager.getClass("com.mxw.map.MapTool");
         this._mapData = param1;
         this.swfNamesForMap = [];
         this.swfNamesForBacks = [];
         this.swfNamesForTiles = [];
         this.swfNamesForObjects = [];
         this.swfNamesForLifes = [];
         this.swfNamesForNpcs = [];
         this.swfNamesForMobs = [];
         var _loc5_:Object = this._mapData.objects;
         for each(_loc6_ in _loc5_)
         {
            _loc3_ = _loc2_.getObjObject(_loc6_.oS,_loc6_.l0,_loc6_.l1,_loc6_.l2);
            if(_loc3_)
            {
               _loc7_ = _loc3_[0];
               this.addSwfName(this.swfNamesForObjects,_loc7_.value.swfName);
               this.addSwfName(this.swfNamesForMap,_loc7_.value.swfName);
            }
         }
         _loc8_ = this._mapData.backs;
         for(_loc4_ in _loc8_)
         {
            _loc9_ = _loc8_[_loc4_];
            if(_loc9_.bS != "")
            {
               _loc3_ = _loc2_.getBackObject(_loc9_.bS,_loc9_.no,_loc9_.type);
               this.addSwfName(this.swfNamesForBacks,_loc3_.value.swfName);
               this.addSwfName(this.swfNamesForMap,_loc3_.value.swfName);
            }
         }
         _loc10_ = this._mapData.tiles;
         for(_loc4_ in _loc10_)
         {
            _loc11_ = _loc10_[_loc4_];
            _loc3_ = _loc2_.getTileObject(_loc11_.tS,_loc11_.u,_loc11_.no);
            this.addSwfName(this.swfNamesForTiles,_loc3_.value.swfName);
            this.addSwfName(this.swfNamesForMap,_loc3_.value.swfName);
         }
      }
      
      private function addSwfName(param1:Array, param2:String) : void
      {
         if(param1.indexOf(param2) == -1)
         {
            param1.push(param2);
         }
      }
      
      public function fullAllSwfNames() : Array
      {
         var _loc3_:* = undefined;
         var _loc1_:Array = this.swfNamesForAll;
         var _loc2_:Array = [];
         for each(_loc3_ in _loc1_)
         {
            if(_loc3_)
            {
               _loc2_.push(ImgUtil.getFullSwfName(_loc3_));
            }
         }
         return _loc2_;
      }
      
      public function get swfNamesForAll() : Array
      {
         return this.swfNamesForMap.concat(this.swfNamesForSkills);
      }
      
      public function getNumSwfToLoad() : int
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc1_:Array = this.swfNamesForAll;
         var _loc2_:int = 0;
         for each(_loc3_ in _loc1_)
         {
            _loc4_ = SwfLibManager.getInstance().hasSWfLoaded(ImgUtil.getFullSwfName(_loc3_));
            if(_loc4_ == 0 || _loc4_ == 1)
            {
               _loc2_++;
            }
         }
         return _loc2_;
      }
      
      public function set skillInfoList(param1:Array) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         this._skillInfoList = param1;
         this.swfNamesForSkills = [];
         for each(_loc2_ in this._skillInfoList)
         {
            _loc3_ = int(_loc2_.id);
            _loc4_ = "Skill_" + ImgUtil.getSkillNumName(_loc3_);
            this.swfNamesForSkills.push(_loc4_);
         }
      }
   }
}

