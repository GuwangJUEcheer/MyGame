package com.mxw.roles.numericalValue
{
   import com.mxw.common.API;
   import com.mxw.data.CharacterStats;
   
   public class PlayerPointPolicy
   {
      
      public function PlayerPointPolicy()
      {
         super();
      }
      
      public static function createAutoAPData() : Object
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc1_:CharacterStats = API.dataCenter.stats;
         var _loc2_:Object = {
            "atk":0,
            "def":0,
            "bsk":0,
            "avd":0
         };
         var _loc3_:int = _loc1_.remainingAp;
         _loc4_ = Math.floor(_loc3_ * 2 / 5);
         _loc5_ = Math.floor(_loc3_ * 1 / 5);
         _loc6_ = Math.floor(_loc3_ * 1 / 5);
         _loc7_ = Math.floor(_loc3_ * 1 / 5);
         var _loc8_:* = int(_loc3_ - _loc4_ - _loc5_ - _loc6_ - _loc7_);
         if(_loc8_ > 0)
         {
            _loc4_++;
            _loc8_--;
         }
         if(_loc8_ > 0)
         {
            _loc5_++;
            _loc8_--;
         }
         if(_loc8_ > 0)
         {
            _loc6_++;
            _loc8_--;
         }
         if(_loc8_ > 0)
         {
            _loc7_++;
            _loc8_--;
         }
         _loc2_.atk = _loc4_;
         _loc2_.def = _loc5_;
         _loc2_.bsk = _loc6_;
         _loc2_.avd = _loc7_;
         return _loc2_;
      }
      
      private static function createAPPolicy(param1:int, param2:int, param3:int) : Object
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(param1 > param2 + 5)
         {
            _loc4_ = param3;
         }
         else if(param1 == param2 + 5)
         {
            _loc5_ = param3 / 5 * 1;
            _loc4_ = param3 - _loc5_;
         }
         else
         {
            _loc5_ = param2 + 5 - param1;
            _loc5_ = _loc5_ > param3 ? param3 : _loc5_;
            _loc4_ = param3 - _loc5_;
         }
         return {
            "main":_loc4_,
            "sec":_loc5_
         };
      }
   }
}

