package com.mxw.roles.numericalValue
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.mobAttack.SkillDataTool;
   
   public class FightValue
   {
      
      public function FightValue()
      {
         super();
      }
      
      public static function computePetEqpAttribute(param1:Array) : CharacterAttribute
      {
         var _loc3_:CocoEquip = null;
         var _loc2_:CharacterAttribute = new CharacterAttribute();
         for each(_loc3_ in param1)
         {
            _loc2_.append(_loc3_);
         }
         return _loc2_;
      }
      
      public static function getSkillCooltime(param1:int, param2:int) : Number
      {
         if(param1 == 4009)
         {
            return 5000;
         }
         var _loc3_:int = SkillDataTool.getSkillCooltime(param1,param2);
         if(param1 != Job0.flashJump && param1 != Job0.flashMove && param1 != Job0.darkSight && param1 != Job0.deDarkSight)
         {
            _loc3_ -= int((attackSpeed - 160) * attackSpeed / (2 * attackSpeed - 160) + 0.35);
            if(_loc3_ < 100)
            {
               _loc3_ = 100;
            }
         }
         return _loc3_;
      }
      
      public static function computePetPsvSkillAttribute(param1:Array) : CharacterAttribute
      {
         var _loc3_:SkillInfo = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:CharacterAttribute = new CharacterAttribute();
         for each(_loc3_ in param1)
         {
            _loc4_ = SkillDataTool.getPetSkillAttr(_loc3_.id);
            _loc5_ = _loc3_.skillLevel;
            _loc6_ = int(_loc4_["value"]);
            if(_loc4_)
            {
               switch(_loc4_["type"])
               {
                  case "maxhp":
                     _loc2_.MHPR = _loc6_ * _loc5_;
                     break;
                  case "maxmp":
                     _loc2_.MMPR = _loc6_ * _loc5_;
                     break;
                  case "atk":
                     _loc2_.ATKR = _loc6_ * _loc5_;
                     break;
                  case "bsk":
                     _loc2_.BSKR = _loc6_ * _loc5_;
                     break;
                  case "avd":
                     _loc2_.AVDR = _loc6_ * _loc5_;
                     break;
                  case "def":
                     _loc2_.DEFR = _loc6_ * _loc5_;
                     break;
                  case "wlkspeed":
                     _loc2_.walkSpeedR = _loc6_ * _loc5_;
                     break;
                  case "atkspeed":
                     _loc2_.attackSpeedR = _loc6_ * _loc5_;
               }
            }
         }
         return _loc2_;
      }
      
      public static function get def() : Number
      {
         return new MyNumValue().def;
      }
      
      public static function get attackSpeed() : Number
      {
         return new MyNumValue().attackSpeed;
      }
      
      public static function getPetValue(param1:int) : PetAddValue
      {
         var _loc2_:CocoPet = API.petManage.getPetData(param1);
         if(!_loc2_)
         {
            return null;
         }
         return new PetAddValue(_loc2_);
      }
      
      public static function get atk() : Number
      {
         return new MyNumValue().atk;
      }
      
      public static function get bsk() : Number
      {
         return new MyNumValue().bsk;
      }
      
      public static function get walkSpeedFactor() : Number
      {
         return new MyNumValue().walkSpeedFactor;
      }
      
      public static function get walkSpeed() : Number
      {
         return new MyNumValue().walkSpeed;
      }
      
      public static function get avd() : Number
      {
         return new MyNumValue().avd;
      }
   }
}

