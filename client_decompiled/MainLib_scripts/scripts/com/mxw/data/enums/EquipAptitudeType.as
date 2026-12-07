package com.mxw.data.enums
{
   public class EquipAptitudeType
   {
      
      public static const NONE:int = 0;
      
      public static const WHITE:int = 1;
      
      public static const BLUE:int = 2;
      
      public static const GREEN:int = 3;
      
      public static const PURPLE:int = 4;
      
      public static const ORANGE:int = 5;
      
      public static const MYTH:int = 6;
      
      public static const EquipColors:Array = [0,16777215,589593,40191,9503487,16773120,16763100];
      
      public function EquipAptitudeType()
      {
         super();
      }
      
      public static function getEquipColor(param1:int) : uint
      {
         return EquipColors[param1];
      }
   }
}

