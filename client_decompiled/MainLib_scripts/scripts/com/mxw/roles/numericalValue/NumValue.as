package com.mxw.roles.numericalValue
{
   import com.mxw.data.CharacterStats;
   
   public class NumValue
   {
      
      protected var _stats:CharacterStats;
      
      public function NumValue()
      {
         super();
      }
      
      public function get def() : int
      {
         return this.getStats().sec_def;
      }
      
      protected function getStats() : CharacterStats
      {
         return this._stats;
      }
      
      public function get walkSpeedFactor() : Number
      {
         return 1.4 * this.walkSpeed / 100;
      }
      
      public function get avd() : int
      {
         return this.getStats().sec_avd;
      }
      
      public function get atk() : int
      {
         return this.getStats().sec_atk;
      }
      
      public function get bsk() : int
      {
         return this.getStats().sec_bsk;
      }
      
      public function setStats(param1:CharacterStats) : void
      {
         this._stats = param1;
      }
      
      public function get walkSpeed() : Number
      {
         return this.getStats().sec_wlkSpeed;
      }
      
      public function get attackSpeed() : Number
      {
         return this.getStats().sec_atkSpeed;
      }
   }
}

