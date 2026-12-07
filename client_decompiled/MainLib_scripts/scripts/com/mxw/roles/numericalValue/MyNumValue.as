package com.mxw.roles.numericalValue
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.CharacterStats;
   
   public class MyNumValue extends NumValue
   {
      
      public function MyNumValue()
      {
         super();
      }
      
      public static function getInstance() : NumValue
      {
         return InstanceManager.createSingletonInstance(NumValue);
      }
      
      override protected function getStats() : CharacterStats
      {
         return API.dataCenter.stats;
      }
      
      override public function get walkSpeedFactor() : Number
      {
         return super.walkSpeedFactor;
      }
   }
}

