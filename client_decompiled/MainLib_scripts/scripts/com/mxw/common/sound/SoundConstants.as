package com.mxw.common.sound
{
   import com.mxw.data.enums.CocoJob;
   
   public class SoundConstants
   {
      
      public static const SOUND_BAOJI_FIRE:String = "Sound_BaoJi_Fire";
      
      public static const SOUND_BAOJI_WATER:String = "Sound_BaoJi_Water";
      
      public static const SOUND_BAOJI_LIGHTING:String = "Sound_BaoJi_Lighting";
      
      public static const SOUND_BAOJI_WIND:String = "Sound_BaoJi_Wind";
      
      public static const SOUND_DEAD_FIRE:String = "Sound_Dead_Fire";
      
      public static const SOUND_DEAD_WATER:String = "Sound_Dead_Water";
      
      public static const SOUND_DEAD_LIGHTING:String = "Sound_Dead_Lighting";
      
      public static const SOUND_DEAD_WIND:String = "Sound_Dead_Wind";
      
      public static const SOUND_SELECT_FIRE:String = "Sound_Select_Fire";
      
      public static const SOUND_SELECT_WATER:String = "Sound_Select_Water";
      
      public static const SOUND_SELECT_LIGHTING:String = "Sound_Select_Lighting";
      
      public static const SOUND_SELECT_WIND:String = "Sound_Select_Wind";
      
      public static const SOUND_MAI_FIRE:String = "Sound_Mai_Fire";
      
      public static const SOUND_MAI_WATER:String = "Sound_Mai_Water";
      
      public static const SOUND_MAI_LIGHTING:String = "Sound_Mai_Lighting";
      
      public static const SOUND_MAI_WIND:String = "Sound_Mai_Wind";
      
      public static const SOUND_MOVEMENT_JUMP:String = "Sound_Movement_Jump";
      
      public static const SOUND_MOVEMENT_LAND:String = "Sound_Movement_Land";
      
      public static const SOUND_COMMONSKILL_FLASH:String = "Sound_CommonSkill_Flash";
      
      public static const SOUND_SINGLEMAP_MESOPICKUP:String = "Sound_SingleMap_MesoPickup";
      
      public static const SOUND_POUF:String = "Sound_Pouf";
      
      public static const SOUND_SHOULIJIAN:String = "Sound_ShouLiJian";
      
      public function SoundConstants()
      {
         super();
      }
      
      public static function GetMaiSound(param1:int) : String
      {
         switch(param1)
         {
            case CocoJob.NINJA_FIRE:
               return SOUND_MAI_FIRE;
            case CocoJob.NINJA_WATER:
               return SOUND_MAI_WATER;
            case CocoJob.NINJA_LIGHTING:
               return SOUND_MAI_LIGHTING;
            case CocoJob.NINJA_WIND:
               return SOUND_MAI_WIND;
            default:
               return null;
         }
      }
      
      public static function GetSelectSound(param1:int) : String
      {
         switch(param1)
         {
            case CocoJob.NINJA_FIRE:
               return SOUND_SELECT_FIRE;
            case CocoJob.NINJA_WATER:
               return SOUND_SELECT_WATER;
            case CocoJob.NINJA_LIGHTING:
               return SOUND_SELECT_LIGHTING;
            case CocoJob.NINJA_WIND:
               return SOUND_SELECT_WIND;
            default:
               return null;
         }
      }
      
      public static function GetBaoJiSound(param1:int) : String
      {
         switch(param1)
         {
            case CocoJob.NINJA_FIRE:
               return SOUND_BAOJI_FIRE;
            case CocoJob.NINJA_WATER:
               return SOUND_BAOJI_WATER;
            case CocoJob.NINJA_LIGHTING:
               return SOUND_BAOJI_LIGHTING;
            case CocoJob.NINJA_WIND:
               return SOUND_BAOJI_WIND;
            default:
               return null;
         }
      }
      
      public static function GetDeadSound(param1:int) : String
      {
         switch(param1)
         {
            case CocoJob.NINJA_FIRE:
               return SOUND_DEAD_FIRE;
            case CocoJob.NINJA_WATER:
               return SOUND_DEAD_WATER;
            case CocoJob.NINJA_LIGHTING:
               return SOUND_DEAD_LIGHTING;
            case CocoJob.NINJA_WIND:
               return SOUND_DEAD_WIND;
            default:
               return null;
         }
      }
   }
}

