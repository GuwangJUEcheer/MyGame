package com.mxw.common.tools
{
   public class EquipItemType
   {
      
      public static const EquipA:int = 101;
      
      public static const EquipB:int = 102;
      
      public static const EquipC:int = 103;
      
      public static const EquipD:int = 104;
      
      public static const EquipE:int = 105;
      
      public static const EquipF:int = 106;
      
      public static const EquipG:int = 107;
      
      public static const EquipH:int = 108;
      
      public static const EquipI:int = 109;
      
      public static const EquipJ:int = 110;
      
      public static const EquipK:int = 111;
      
      public static const EquipL:int = 112;
      
      public static const EquipS1:int = 120;
      
      public static const EquipSZ:int = 121;
      
      public static const HuiZhang:int = 141;
      
      public static const PetA:int = 201;
      
      public static const PetB:int = 202;
      
      public static const PetC:int = 203;
      
      public static const PetD:int = 204;
      
      public function EquipItemType()
      {
         super();
      }
      
      public static function lowerFirst(param1:String) : String
      {
         return param1.charAt(0).toLowerCase() + param1.substr(1,param1.length);
      }
      
      public static function getAttriNameFromId(param1:int) : String
      {
         var _loc2_:String = getTypeNameFromId(param1);
         if(null != _loc2_)
         {
            return _loc2_.charAt(0).toLowerCase() + _loc2_.substr(1,_loc2_.length);
         }
         return null;
      }
      
      public static function getTypeFromId(param1:int) : int
      {
         return int(parseInt(lpad(param1,8).slice(0,4)));
      }
      
      public static function getTypeString(param1:int) : String
      {
         switch(param1)
         {
            case EquipA:
               return "EquipA";
            case EquipB:
               return "EquipB";
            case EquipC:
               return "EquipC";
            case EquipD:
               return "EquipD";
            case EquipE:
               return "EquipE";
            case EquipF:
               return "EquipF";
            case EquipG:
               return "EquipG";
            case EquipH:
               return "EquipH";
            case EquipI:
               return "EquipI";
            case EquipJ:
               return "EquipJ";
            case EquipK:
               return "EquipK";
            case EquipL:
               return "EquipL";
            case EquipS1:
               return "EquipS1";
            case EquipSZ:
               return "EquipSZ";
            case HuiZhang:
               return "HuiZhang";
            case PetA:
               return "PetA";
            case PetB:
               return "PetB";
            case PetC:
               return "PetC";
            case PetD:
               return "PetD";
            default:
               return null;
         }
      }
      
      public static function lpad(param1:int, param2:int, param3:String = "0") : String
      {
         var _loc4_:String = String(param1);
         var _loc5_:int = _loc4_.length;
         if(_loc5_ < param2)
         {
            _loc4_ = new Array(param2 - _loc5_ + 1).join(param3) + _loc4_;
         }
         return _loc4_;
      }
      
      public static function getTypeNameFromId(param1:int) : String
      {
         var _loc2_:int = getTypeFromId(param1);
         return getTypeString(_loc2_);
      }
   }
}

