package com.mxw.common.gameCommon.managers
{
   public class VersionManager
   {
      
      public var version:Object;
      
      public function VersionManager()
      {
         super();
      }
      
      public static function getInstance() : VersionManager
      {
         return InstanceManager.createSingletonInstance(VersionManager) as VersionManager;
      }
      
      public function getVersion(param1:String) : String
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:Array = null;
         if(param1.indexOf("/dat/") != -1)
         {
            if(param1.indexOf("GameData") != -1)
            {
               _loc2_ = "dat";
            }
            else
            {
               _loc3_ = param1.split("/");
               _loc4_ = _loc3_[_loc3_.length - 1];
               if(_loc4_.indexOf("_") != -1)
               {
                  _loc2_ = "dat_" + _loc3_[_loc3_.length - 2];
               }
               else
               {
                  _loc2_ = "dat_Item";
               }
            }
         }
         if(param1.indexOf("/asset/") != -1)
         {
            _loc2_ = "asset";
         }
         if(param1.indexOf("/swf/") != -1)
         {
            _loc5_ = param1.split("/");
            _loc2_ = _loc5_[_loc5_.length - 2];
         }
         if(param1.indexOf("/mp3/") != -1)
         {
            _loc6_ = param1.split("/");
            _loc2_ = _loc6_[_loc6_.length - 1];
         }
         if(Boolean(this.version) && this.version.hasOwnProperty(_loc2_))
         {
            return this.version[_loc2_];
         }
         return "";
      }
   }
}

