package com.mxw.roles.avatar
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.BitmapData;
   
   public class RoleReplacer
   {
      
      public static var BmdMob:BitmapData;
      
      public static var BmdChar:BitmapData;
      
      public static const REPLACER_CHAR:int = 1;
      
      public static const REPLACER_NPC:int = 2;
      
      public static const REPLACER_MOB:int = 3;
      
      public static const ORI_CHAR:Object = {
         "x":26,
         "y":100
      };
      
      public static const ORI_MOB:Object = {
         "x":49,
         "y":76
      };
      
      public function RoleReplacer()
      {
         super();
      }
      
      public static function getReplacer(param1:int) : BitmapData
      {
         switch(param1)
         {
            case REPLACER_CHAR:
            case REPLACER_NPC:
            case REPLACER_MOB:
               if(BmdChar == null)
               {
                  BmdChar = InstanceManager.createInstance("Replacer_char",[0,0]) as BitmapData;
               }
               return BmdChar;
            default:
               return null;
         }
      }
      
      public static function getOrigin(param1:int) : Object
      {
         switch(param1)
         {
            case REPLACER_CHAR:
            case REPLACER_NPC:
            case REPLACER_MOB:
               return ORI_CHAR;
            default:
               return null;
         }
      }
   }
}

