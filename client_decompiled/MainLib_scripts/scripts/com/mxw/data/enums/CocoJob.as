package com.mxw.data.enums
{
   public final class CocoJob
   {
      
      public static const NINJA_FIRE:int = 100;
      
      public static const NINJA_WATER:int = 200;
      
      public static const NINJA_LIGHTING:int = 300;
      
      public static const NINJA_WIND:int = 400;
      
      public static const NINJA_EARTH:int = 500;
      
      public function CocoJob()
      {
         super();
      }
      
      public static function getAllJobs(param1:int) : Array
      {
         if(param1 >= 1000)
         {
            return [0];
         }
         var _loc2_:Array = [];
         if(param1 == 0)
         {
            _loc2_.push(0);
            return _loc2_;
         }
         if(param1 % 100 == 0)
         {
            _loc2_.push(0);
            _loc2_.push(param1);
            return _loc2_;
         }
         if(param1 % 10 == 0)
         {
            _loc2_.push(0);
            _loc2_.push(Math.floor(param1 / 100) * 100);
            _loc2_.push(param1);
            return _loc2_;
         }
         while(param1 % 10 != 0)
         {
            _loc2_.push(param1);
            param1--;
         }
         _loc2_.push(Math.floor(param1 / 10) * 10);
         _loc2_.push(Math.floor(param1 / 100) * 100);
         _loc2_.push(0);
         return _loc2_.reverse();
      }
      
      public static function isJob(param1:int, param2:int) : Boolean
      {
         return param1 == param2;
      }
      
      public static function isFirstJob(param1:int, param2:int) : Boolean
      {
         return param2 / 100 * 100 == param1;
      }
      
      public static function isFourthJob(param1:int) : Boolean
      {
         return param1 % 10 == 2;
      }
      
      public static function isSecondJob(param1:int, param2:int) : Boolean
      {
         return param2 / 10 * 10 == param1;
      }
   }
}

