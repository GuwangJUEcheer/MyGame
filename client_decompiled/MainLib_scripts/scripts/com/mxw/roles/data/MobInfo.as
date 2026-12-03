package com.mxw.roles.data
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   
   public class MobInfo
   {
      
      public var level:int;
      
      public var def:int;
      
      public var maxMP:int;
      
      public var area:int;
      
      public var hideName:int;
      
      public var commonAttack:String;
      
      public var atk:int;
      
      public var exp:int;
      
      public var canJump:int;
      
      public var areaChaseY:int;
      
      public var firstAttack:int;
      
      public var ai:int;
      
      public var petLink:int;
      
      public var default_:Object;
      
      public var bsk:int;
      
      public var getCP:int;
      
      public var speed:int;
      
      public var walkRate:int;
      
      public var eva:int;
      
      public var speak:Object;
      
      public var HPgaugeHide:int;
      
      public var areaChase:int;
      
      public var fixDamage:int;
      
      public var maxHP:Number;
      
      public var boss:int;
      
      public var mbookID:int;
      
      public var areaY:int;
      
      public var link:String;
      
      public var category:int;
      
      public function MobInfo()
      {
         super();
      }
      
      public static function getMobInfo(param1:int) : MobInfo
      {
         return InstanceManager.createUniqueInstance(MobInfo,param1,[param1]);
      }
      
      public static function getFromMobData(param1:Object) : MobInfo
      {
         var _loc4_:String = null;
         var _loc2_:Object = param1.info;
         var _loc3_:MobInfo = new MobInfo();
         for(_loc4_ in _loc2_)
         {
            if(_loc3_.hasOwnProperty(_loc4_))
            {
               if(_loc4_ != "default")
               {
                  _loc3_[_loc4_] = _loc2_[_loc4_];
               }
               else
               {
                  _loc3_.default_ = _loc2_[_loc4_];
               }
            }
         }
         if(_loc3_.walkRate == 0)
         {
            _loc3_.walkRate = 5;
         }
         return _loc3_;
      }
   }
}

