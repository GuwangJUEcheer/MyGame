package com.mxw.common.data.skills
{
   public class PetSkillConst
   {
      
      public static const Attack1:int = 101;
      
      public static const Attack2:int = 102;
      
      public static const Attack3:int = 103;
      
      public static const cureHp:int = 104;
      
      public static const cureMp:int = 105;
      
      public static const ReduceAtk:int = 109;
      
      public static const ReduceDef:int = 112;
      
      public static const ReduceBsk:int = 106;
      
      public static const ReduceAvd:int = 113;
      
      public static const ReduceWlkSpeed:int = 107;
      
      public static const ReduceAtkSpeed:int = 114;
      
      public static const LoseMp:int = 116;
      
      public static const Stun:int = 111;
      
      public static const Poison:int = 122;
      
      public static const NiuGuiZhiWo:int = 123;
      
      public static const RongYanYu:int = 124;
      
      public static const ShuiLongDun:int = 125;
      
      public static const AddAtk:int = 117;
      
      public static const AddDef:int = 110;
      
      public static const AddBsk:int = 121;
      
      public static const AddAvd:int = 119;
      
      public static const MPBuff:int = 118;
      
      public static const HPBuff:int = 120;
      
      public static const BeatBack:int = 108;
      
      public static const PsvMaxhp:int = 201;
      
      public static const PsvMaxmp:int = 202;
      
      public static const PsvAtk:int = 203;
      
      public static const PsvDef:int = 204;
      
      public static const PsvBsk:int = 205;
      
      public static const PsvAvd:int = 206;
      
      public static const PsvWlkSpeed:int = 207;
      
      public static const PsvAtkSpeed:int = 208;
      
      public function PetSkillConst()
      {
         super();
      }
      
      public static function isTriggeredSkill(param1:int) : Boolean
      {
         if(param1 > 105 && param1 < 223)
         {
            return true;
         }
         return false;
      }
      
      public static function isDirectAttackSkill(param1:int) : Boolean
      {
         return param1 == Attack1 || param1 == Attack2 || param1 == Attack3;
      }
   }
}

