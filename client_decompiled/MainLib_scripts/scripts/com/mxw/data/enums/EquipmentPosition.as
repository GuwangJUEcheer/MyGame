package com.mxw.data.enums
{
   public class EquipmentPosition
   {
      
      public static const EquipA:int = -1;
      
      public static const EquipB:int = -2;
      
      public static const EquipC:int = -3;
      
      public static const EquipD:int = -4;
      
      public static const EquipE:int = -5;
      
      public static const EquipF:int = -6;
      
      public static const EquipG:int = -7;
      
      public static const EquipH:int = -8;
      
      public static const EquipI:int = -9;
      
      public static const EquipJ:int = -10;
      
      public static const EquipK:int = -11;
      
      public static const EquipL:int = -12;
      
      public static const EquipS1:int = -20;
      
      public static const EquipSZ:int = -21;
      
      public static const HuiZhang:int = -22;
      
      public static const KunChongA:int = -200;
      
      public static const KunChongB:int = -201;
      
      public static const KunChongC:int = -202;
      
      public static const KunChongD:int = -203;
      
      public static const KunChongE:int = -205;
      
      public static const PetA:int = 1;
      
      public static const PetB:int = 2;
      
      public static const PetC:int = 3;
      
      public static const PetD:int = 4;
      
      public static const PetE:int = 5;
      
      public static const HunJie:int = -50;
      
      public static const JIAN:int = -100;
      
      public static const JING:int = -101;
      
      public static const LingQi:int = -23;
      
      public static const RenJu:int = -24;
      
      public function EquipmentPosition()
      {
         super();
      }
      
      public static function getItemEquipPosition(param1:int) : int
      {
         var _loc2_:int = getTypeFromId(param1);
         var _loc3_:int = getItemTypeFromId(param1);
         if(_loc3_ == 19)
         {
            return HunJie;
         }
         if(_loc3_ == 20)
         {
            return LingQi;
         }
         if(_loc3_ == 65)
         {
            return RenJu;
         }
         switch(_loc2_)
         {
            case 101:
               return EquipA;
            case 102:
               return EquipB;
            case 103:
               return EquipC;
            case 104:
               return EquipD;
            case 105:
               return EquipE;
            case 106:
               return EquipF;
            case 107:
               return EquipG;
            case 108:
               return EquipH;
            case 109:
               return EquipI;
            case 110:
               return EquipJ;
            case 111:
               return EquipK;
            case 112:
               return EquipL;
            case 120:
               return EquipS1;
            case 121:
               return EquipSZ;
            case 141:
               return HuiZhang;
            case 201:
               return PetA;
            case 202:
               return PetB;
            case 203:
               return PetC;
            case 204:
               return PetD;
            case 205:
               return PetE;
            case 131:
               return KunChongE;
            case 1710:
               return JIAN;
            case 1720:
               return JING;
            case 2010:
               return LingQi;
            case 6500:
               return RenJu;
            default:
               return int.MIN_VALUE;
         }
      }
      
      public static function lpad(param1:int, param2:int, param3:String = "0") : String
      {
         var _loc4_:String = param1;
         var _loc5_:int = _loc4_.length;
         if(_loc5_ < param2)
         {
            _loc4_ = new Array(param2 - _loc5_ + 1).join(param3) + _loc4_;
         }
         return _loc4_;
      }
      
      public static function getItemTypeFromId(param1:int) : int
      {
         return int(param1 / 1000000);
      }
      
      public static function getTypeFromId(param1:int) : int
      {
         return int(param1 / 10000);
      }
      
      public static function getAttriTypeNameFromPos(param1:int) : String
      {
         var _loc2_:String = getAttriNameFromPos(param1);
         if(_loc2_.indexOf("ring") !== 0)
         {
            _loc2_ = "ring";
         }
         return _loc2_;
      }
      
      public static function getAttriNameFromPos(param1:int) : String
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
            case HunJie:
               return "HunJie";
            case JIAN:
               return "Jian";
            case JING:
               return "Jing";
            case LingQi:
               return "LingQi";
            case RenJu:
               return "RenJu";
            default:
               return null;
         }
      }
   }
}

