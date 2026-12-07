package com.mxw.roles.mobAttack
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.SkillReqTable;
   import com.mxw.data.enums.CocoBuffStatType;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.ActionPet;
   import flash.geom.Rectangle;
   
   public class SkillDataTool
   {
      
      public static const DEBUFF_TYPE_DEBUFF:int = 101;
      
      public static const DEBUFF_TYPE_DAMAGE:int = 100;
      
      private static var _isLoadingItemObj:Boolean = false;
      
      public static const DEBUFF_TYPE_DAMAGE_DEBUFF:int = 102;
      
      public static const DEBUFF_TYPE_NONE:int = 103;
      
      public function SkillDataTool()
      {
         super();
      }
      
      public static function getPetSkillAddedAtk(param1:int, param2:int) : int
      {
         var _loc3_:int = getPetSkillValue2(param1,param2);
         if(!_loc3_)
         {
            _loc3_ = getPetSkillValue(param1,param2);
         }
         return _loc3_;
      }
      
      public static function getEffect3Obejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Object = null;
         if(_loc3_["effect3"] != null)
         {
            _loc4_ = _loc3_["effect3"];
         }
         return _loc4_;
      }
      
      public static function getSkillHitRect(param1:int) : Rectangle
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc2_:int = getSkillRange(param1);
         var _loc5_:Rectangle = new Rectangle();
         switch(_loc2_)
         {
            case 1:
               _loc3_ = {
                  "x":-100,
                  "y":-100
               };
               _loc4_ = {
                  "x":0,
                  "y":50
               };
               break;
            case 3:
               _loc3_ = {
                  "x":-150,
                  "y":-150
               };
               _loc4_ = {
                  "x":150,
                  "y":50
               };
               break;
            case 2:
               _loc3_ = {
                  "x":-400,
                  "y":-100
               };
               _loc4_ = {
                  "x":0,
                  "y":50
               };
               break;
            case 4:
               _loc3_ = {
                  "x":-1200,
                  "y":-600
               };
               _loc4_ = {
                  "x":1200,
                  "y":600
               };
               break;
            default:
               _loc3_ = {
                  "x":0,
                  "y":0
               };
               _loc4_ = {
                  "x":0,
                  "y":0
               };
         }
         _loc5_.left = _loc3_.x;
         _loc5_.top = _loc3_.y;
         _loc5_.right = _loc4_.x;
         _loc5_.bottom = _loc4_.y;
         var _loc6_:int = getSkillMaxRange(param1);
         if(_loc6_ > 0)
         {
            _loc5_.left = -_loc6_;
            _loc5_.right = 0;
         }
         if(param1 == Job0.Mob8014 || param1 == Job0.Mob8015)
         {
            _loc5_.left *= 2;
            _loc5_.top *= 2;
            _loc5_.right *= 2;
            _loc5_.bottom *= 2;
         }
         return _loc5_;
      }
      
      public static function getEffect0Obejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Object = null;
         if(_loc3_["effect0"] != null)
         {
            _loc4_ = _loc3_["effect0"];
         }
         return _loc4_;
      }
      
      public static function getPetAffectedObejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getPetSkillData(param1);
         var _loc4_:Object = null;
         if(_loc3_["affected"] != null)
         {
            _loc4_ = _loc3_["affected"];
         }
         return _loc4_;
      }
      
      public static function getPrepareObject(param1:int, param2:int) : Object
      {
         var _loc4_:Object = null;
         var _loc3_:Object = getSkillData(param1);
         if(_loc3_["prepare"] != null)
         {
            _loc4_ = _loc3_["prepare"];
         }
         return _loc4_;
      }
      
      public static function getHitObject(param1:int) : Object
      {
         var _loc2_:Object = getSkillData(param1);
         return getHitObjectFromSkillObj(_loc2_);
      }
      
      public static function getSkillTarget(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","target"]);
      }
      
      public static function getPetSkillReqLevel(param1:int) : int
      {
         var _loc2_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","open","reqLevel"]);
      }
      
      public static function getPetSkillHitRect(param1:int) : Rectangle
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc2_:int = getPetSkillRange(param1);
         var _loc5_:Rectangle = new Rectangle();
         switch(_loc2_)
         {
            case 1:
               _loc3_ = {
                  "x":-100,
                  "y":-100
               };
               _loc4_ = {
                  "x":0,
                  "y":0
               };
               break;
            case 3:
               _loc3_ = {
                  "x":-150,
                  "y":-200
               };
               _loc4_ = {
                  "x":150,
                  "y":100
               };
               break;
            case 2:
               _loc3_ = {
                  "x":-400,
                  "y":-100
               };
               _loc4_ = {
                  "x":0,
                  "y":0
               };
               break;
            default:
               _loc3_ = {
                  "x":0,
                  "y":0
               };
               _loc4_ = {
                  "x":0,
                  "y":0
               };
         }
         _loc5_.left = _loc3_.x;
         _loc5_.top = _loc3_.y;
         _loc5_.right = _loc4_.x;
         _loc5_.bottom = _loc4_.y;
         return _loc5_;
      }
      
      public static function getSkillProb(param1:int, param2:int) : Number
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Number = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","trigger","probBase"]);
         var _loc5_:Number = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","trigger","probLevel"]);
         return int(_loc4_ + _loc5_ * param2);
      }
      
      public static function isSkillXinfa(param1:int) : Boolean
      {
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","desc","xinfa"]);
         return _loc3_ == 1;
      }
      
      public static function getPetHitAfter(param1:int, param2:int = 0) : int
      {
         var _loc3_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc3_,["hit","hitAfter"]);
      }
      
      public static function getSkillAttackCount(param1:int) : int
      {
         return 1;
      }
      
      public static function getEffect2Obejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Object = null;
         if(_loc3_["effect2"] != null)
         {
            _loc4_ = _loc3_["effect2"];
         }
         return _loc4_;
      }
      
      public static function getSkillReqSkill(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","open","reqLevel"]);
      }
      
      public static function getSkillValue(param1:int, param2:int) : Number
      {
         switch(param1)
         {
            case 4005:
               return 160;
            case 4008:
               return 350;
            case 4010:
               return 260;
            case 4011:
               return 220;
            default:
               var _loc3_:Object = getSkillData(param1);
               var _loc4_:Number = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","valueBase"]);
               var _loc5_:Number = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","valueLevel"]);
               return _loc4_ + _loc5_ * param2;
         }
      }
      
      public static function getEffectObejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getSkillData(param1);
         if(!_loc3_)
         {
            return null;
         }
         var _loc4_:Object = null;
         if(_loc3_["effect"] != null)
         {
            _loc4_ = _loc3_["effect"];
         }
         return _loc4_;
      }
      
      public static function getBallRotatePeriod(param1:int, param2:int) : int
      {
         var _loc4_:int = 0;
         var _loc3_:Object = getBallObejct(param1,param2);
         if(!_loc3_)
         {
            return 0;
         }
         if(_loc3_["rotatePeriod"] != null)
         {
            _loc4_ = int(_loc3_["rotatePeriod"]);
         }
         return _loc4_;
      }
      
      public static function getPetSkillTarget(param1:int) : int
      {
         var _loc2_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","target"]);
      }
      
      public static function getSkillReqBook(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","open","reqBook"]);
      }
      
      public static function getPetSkillDuration(param1:int, param2:int) : int
      {
         var _loc3_:Object = getPetSkillData(param1);
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","timeBase"]);
         var _loc5_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","timeLevel"]);
         return _loc4_ + _loc5_ * param2;
      }
      
      public static function getPetSkillCooltime(param1:int, param2:int) : Number
      {
         var _loc3_:Object = getPetSkillData(param1);
         var _loc4_:Number = ObjectAccessor.getFromObject(_loc3_,["info","cool_down","cdBase"]);
         return _loc4_ * 1000;
      }
      
      public static function getPetSkillAttackCount(param1:int) : int
      {
         return 1;
      }
      
      public static function getSkillReqXielunyan(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","open","reqXielunyan"]);
      }
      
      public static function getPetSkillBuffDesc(param1:int, param2:int) : String
      {
         var _loc3_:Object = getPetSkillData(param1);
         if(!_loc3_)
         {
            return null;
         }
         var _loc4_:String = String(StringTool.getPetSkillString(param1,"buffDesc") || "没有描述");
         if(!_loc4_)
         {
            _loc4_ = StringTool.getPetSkillString(param1,"buffDesc");
         }
         var _loc5_:int = getPetSkillValue(param1,param2);
         var _loc6_:int = getPetSkillDuration(param1,param2);
         _loc4_ = _loc4_.replace("valueTotal",_loc5_);
         return _loc4_.replace("duration",_loc6_ / 1000);
      }
      
      public static function getSkillMp(param1:int, param2:int) : int
      {
         var projectMpPercent:int = 0;
         var projectBaseCost:int = 0;
         var projectCostScale:int = Math.max(0,10000 - Math.max(0,param2 - 1) * 10);
         switch(param1)
         {
            case 9030:
               projectMpPercent = 20;
               break;
            case 9031:
               projectMpPercent = 35;
               break;
            case 9032:
            case 9033:
               projectMpPercent = 5;
         }
         if(projectMpPercent > 0 && API.dataCenter.stats)
         {
            projectBaseCost = Math.max(1,Math.round(API.dataCenter.stats.maxMp * projectMpPercent / 100));
            return Math.max(1,int(projectBaseCost * projectCostScale / 10000));
         }
         var forbiddenMpPercent:int = 0;
         switch(param1)
         {
            case 4005:
            case 4008:
               forbiddenMpPercent = 25;
               break;
            case 4006:
            case 4011:
               forbiddenMpPercent = 35;
               break;
            case 4007:
            case 4010:
            case 4012:
               forbiddenMpPercent = 30;
         }
         if(forbiddenMpPercent > 0 && API.dataCenter.stats)
         {
            return Math.max(1,Math.round(API.dataCenter.stats.maxMp * forbiddenMpPercent / 100));
         }
         var _loc5_:int = 0;
         var _loc3_:Object = getSkillData(param1);
         if(param2 > 100)
         {
            _loc5_ = param2 - 100;
            param2 = 100;
         }
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["info","consume",param2]);
         if(_loc5_ > 0)
         {
            _loc4_ += _loc5_;
         }
         return _loc4_;
      }
      
      public static function getPetSkillReqBook(param1:int) : int
      {
         var _loc2_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","open","reqBook"]);
      }
      
      public static function getSkillMobCount(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","desc","target"]);
         switch(_loc3_)
         {
            case 1:
               return 1;
            case 2:
               return 99;
            default:
               return 0;
         }
      }
      
      public static function isAttackPetSkill(param1:int) : Boolean
      {
         if(param1 > 200)
         {
            return false;
         }
         return true;
      }
      
      public static function getSkillAttr(param1:int) : Object
      {
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:String = ObjectAccessor.getFromObject(_loc2_,["info","type_attr","type"]);
         var _loc4_:Number = ObjectAccessor.getFromObject(_loc2_,["info","type_attr","valueLevel"]);
         return {
            "type":_loc3_,
            "value":_loc4_
         };
      }
      
      public static function getEffect0Depth(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["effect0","z"]);
      }
      
      public static function isPetSkillForPlayer(param1:int) : Boolean
      {
         var _loc2_:Object = getPetSkillData(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","client","forPlayer"]);
         return _loc3_ == 1;
      }
      
      public static function getTriggeredSkill(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["triggerSkill"]);
      }
      
      public static function getPetSkillData(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Skill,"PetSkill");
         return _loc2_[param1];
      }
      
      public static function getSkillAddedAtk(param1:int, param2:int) : int
      {
         var _loc3_:int = getSkillValue2(param1,param2);
         if(!_loc3_)
         {
            _loc3_ = getSkillValue(param1,param2);
         }
         return _loc3_;
      }
      
      public static function getPetBallAfter(param1:int) : int
      {
         var _loc2_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["ball","ballAfter"]);
      }
      
      public static function getPetSkillRange(param1:int) : int
      {
         var _loc2_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","range"]);
      }
      
      public static function getSkillAction(param1:int) : Array
      {
         var _loc5_:String = null;
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:Array = [];
         var _loc4_:Object = _loc2_["action"];
         if(_loc4_ != null)
         {
            for each(_loc5_ in _loc4_)
            {
               _loc3_.push(Action[_loc5_]);
            }
         }
         return _loc3_;
      }
      
      public static function getAffectedObejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Object = null;
         if(_loc3_["affected"] != null)
         {
            _loc4_ = _loc3_["affected"];
         }
         return _loc4_;
      }
      
      public static function getSkillMaxLevel(param1:int) : int
      {
         return 100;
      }
      
      public static function getHitPosYOffset(param1:int, param2:int = 0) : int
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["hit",param2,"pos"]);
         switch(_loc4_)
         {
            case 1:
               return -30;
            default:
               return 0;
         }
      }
      
      public static function isSkillUseful(param1:int) : Boolean
      {
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","client","useful"]);
         return _loc3_ == 1;
      }
      
      public static function getPetSkillAction(param1:int) : Array
      {
         return [ActionPet.attack];
      }
      
      public static function getSkillBuffDesc(param1:int, param2:int) : String
      {
         var _loc3_:String = StringTool.getSkillString(param1,"buffDesc");
         if(!_loc3_)
         {
            _loc3_ = "";
         }
         var _loc4_:Number = getSkillValue(param1,param2);
         var _loc5_:Number = getSkillDuration(param1,param2);
         _loc5_ /= 1000;
         _loc3_ = _loc3_.replace("valueTotal",_loc4_.toFixed(2));
         return _loc3_.replace("duration",_loc5_.toFixed());
      }
      
      public static function getSkillReqLevel(param1:int) : int
      {
         var _loc5_:int = 0;
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","open","reqBook"]);
         if(_loc3_ == 0)
         {
            _loc5_ = ObjectAccessor.getFromObject(_loc2_,["info","open","reqLevel"]);
            return _loc5_ || 0;
         }
         var _loc4_:Object = PicTool.getItemObject(_loc3_);
         if(_loc4_ == null)
         {
            if(!_isLoadingItemObj)
            {
               _isLoadingItemObj = true;
               DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,API.dataCenter.__onLoadItemObj);
            }
            return -1;
         }
         return ObjectAccessor.getFromObject(_loc4_,["info","reqLevel"]);
      }
      
      public static function getPetSkillType(param1:int) : int
      {
         var _loc2_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","skillType"]);
      }
      
      public static function computeIsTriggered(param1:int, param2:int, param3:AbstractLifeObject) : Boolean
      {
         var _loc7_:int = 0;
         var _loc10_:Monster = null;
         var _loc11_:Object = null;
         if(param3 && param3.objectId == API.player.objectId && param1 == Job0.deDarkSight)
         {
            if(Boolean(API.player.isDarkSight) && API.dataCenter.getSkillLevel(Job0.darkSight) <= param2)
            {
               return true;
            }
            return false;
         }
         var _loc4_:int = getSkillProb(param1,param2);
         var _loc5_:int = getDefSkill(param1);
         var _loc6_:int = 0;
         if(param3 == API.player)
         {
            _loc6_ = int(API.dataCenter.getSkillLevel(_loc5_));
            if(_loc5_)
            {
               if(_loc6_ > 0)
               {
                  _loc7_ = getDefSkillValue(_loc5_,_loc6_);
               }
            }
         }
         else if(param3 is Monster)
         {
            _loc10_ = param3 as Monster;
            _loc11_ = MobAttackTool.getMobSkillNode(_loc10_.mobId,_loc5_);
            if(_loc11_)
            {
               _loc7_ = getDefSkillValue(_loc5_,_loc11_["level"]);
            }
         }
         var _loc8_:int = MathAD.rnd(0,100);
         var _loc9_:int = _loc4_ - _loc7_;
         if(_loc9_ >= _loc8_)
         {
            return true;
         }
         return false;
      }
      
      public static function computeIsPetSkillTriggered(param1:int, param2:int, param3:AbstractLifeObject) : Boolean
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc4_:int = getPetSkillProb(param1,param2);
         var _loc5_:int = getPetDefSkill(param1);
         if(param3 == API.player)
         {
            _loc6_ = 1;
            if(_loc5_)
            {
               if(_loc6_ > 0)
               {
                  _loc7_ = getDefSkillValue(_loc5_,_loc6_);
               }
            }
         }
         var _loc8_:int = MathAD.rnd(0,100);
         var _loc9_:int = _loc4_ - _loc7_;
         if(_loc9_ >= _loc8_)
         {
            return true;
         }
         return false;
      }
      
      public static function getPetEffectObejct(param1:int) : Object
      {
         var _loc2_:Object = getPetSkillData(param1);
         if(!_loc2_)
         {
            return null;
         }
         var _loc3_:Object = null;
         if(_loc2_["effect"] != null)
         {
            _loc3_ = _loc2_["effect"];
         }
         return _loc3_;
      }
      
      public static function getSLJName(param1:int) : String
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"AnQi");
         var _loc3_:String = ObjectAccessor.getFromObject(_loc2_,["stage" + param1,"name"]);
         return _loc3_ || "没有找到手里剑名称";
      }
      
      public static function getDefSkill(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","oppositeSkill"]);
      }
      
      public static function isLongCdSkill(param1:int) : Boolean
      {
         return getSkillCooltime(param1,1) > 10000;
      }
      
      public static function getSkillDebuffType(param1:int, param2:Boolean = false) : int
      {
         var _loc3_:Object = param2 ? getPetSkillData(param1) : getSkillData(param1);
         var _loc4_:String = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","type"]);
         if(!param2)
         {
            switch(_loc4_)
            {
               case "attack":
               case "move_to_couple_attack":
                  return DEBUFF_TYPE_DAMAGE;
               case "stun":
               case "poison":
               case "atk_buff":
               case "pet_stun":
               case "pet_poison":
                  return DEBUFF_TYPE_DEBUFF;
               case "suck_hp":
               case "knock_back":
               case "lose_mp":
               case "lose_eq_atk":
               case "lose_eq_def":
               case "lose_jump":
               case "slow":
               case "fix_slow":
               case "reduce_atk_speed":
               case "reduce_avd":
               case "reduce_bsk":
               case "pet_lose_mp":
               case "pet_lose_eq_atk":
               case "pet_lose_eq_def":
               case "pet_lose_jump":
               case "yue_du":
               case "tian_zhao":
                  return DEBUFF_TYPE_DAMAGE_DEBUFF;
               default:
                  return DEBUFF_TYPE_NONE;
            }
         }
         else
         {
            switch(_loc4_)
            {
               case "attack":
                  return DEBUFF_TYPE_DAMAGE;
               default:
                  return DEBUFF_TYPE_DEBUFF;
            }
         }
      }
      
      public static function getHitObjectFromSkillObj(param1:Object) : Object
      {
         var _loc2_:Object = null;
         if(Boolean(param1) && param1["hit"] != null)
         {
            _loc2_ = param1["hit"][0];
         }
         return _loc2_;
      }
      
      public static function getSpecialData(param1:int, param2:int) : Object
      {
         var _loc4_:Object = null;
         var _loc3_:Object = getSkillData(param1);
         if(_loc3_["special"] != null)
         {
            _loc4_ = _loc3_["special"];
         }
         return _loc4_;
      }
      
      public static function isSkillFireLocal(param1:int) : Boolean
      {
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","fireLocal"]);
         if(param1 == Job0.feint10)
         {
            return false;
         }
         return _loc3_ == 1 || param1 == Job0.feint7 || isBossSemanticAreaSkill(param1);
      }
      
      private static function isBossSemanticAreaSkill(param1:int) : Boolean
      {
         return param1 == Job0.Mob8004 || param1 == Job0.Mob8005 || param1 == Job0.Mob8014 || param1 == Job0.Mob8015;
      }
      
      public static function getSkillDuration(param1:int, param2:int) : int
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","timeBase"]);
         var _loc5_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","timeLevel"]);
         return _loc4_ + _loc5_ * param2;
      }
      
      public static function getPetHitObject(param1:int) : Object
      {
         var _loc2_:Object = getPetSkillData(param1);
         return getHitObjectFromSkillObj(_loc2_);
      }
      
      public static function getSkillCooltime(param1:int, param2:int) : int
      {
         switch(param1)
         {
            case 9032:
               return Math.max(1000,20000 - Math.max(0,param2 - 1) * 100);
            case 9033:
               return Math.max(1000,45000 - Math.max(0,param2 - 1) * 100);
            case 4005:
            case 4010:
            case 4012:
               return 180000;
            case 4008:
            case 4011:
               return 240000;
            case 4006:
            case 4007:
               return 300000;
            default:
               var _loc4_:Number = Number(NaN);
               var _loc5_:Number = Number(NaN);
               var _loc6_:int = 0;
               var _loc3_:Object = getSkillData(param1);
               _loc4_ = ObjectAccessor.getFromObject(_loc3_,["info","cool_down",param2]);
               if(_loc4_ == 0)
               {
                  _loc4_ = ObjectAccessor.getFromObject(_loc3_,["info","cool_down","cdBase"]);
                  _loc5_ = ObjectAccessor.getFromObject(_loc3_,["info","cool_down","cdLevel"]);
                  _loc6_ = 1000 * (_loc4_ + param2 * _loc5_);
               }
               else
               {
                  _loc6_ = 1000 * _loc4_;
               }
               return int(Math.max(_loc6_,0));
         }
      }
      
      public static function getSkillReqMai(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","open","reqMai"]);
      }
      
      public static function getEffect1Obejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Object = null;
         if(_loc3_["effect1"] != null)
         {
            _loc4_ = _loc3_["effect1"];
         }
         return _loc4_;
      }
      
      public static function getPetDefSkill(param1:int) : int
      {
         var _loc2_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","oppositeSkill"]);
      }
      
      public static function getDefSkillValue(param1:int, param2:int) : Number
      {
         var _loc5_:Number = Number(NaN);
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Number = ObjectAccessor.getFromObject(_loc3_,["info","type_defence","defProbLevel"]);
         if(param1 == 2010 && param2 > 60)
         {
            _loc5_ = 90 + (param2 - 60) * 0.25;
         }
         else
         {
            _loc5_ = _loc4_ * param2;
         }
         return _loc5_;
      }
      
      public static function getSkillConsumeZQ(param1:int, param2:int) : int
      {
         var projectBaseCost:int = 0;
         var projectCostScale:int = Math.max(0,10000 - Math.max(0,param2 - 1) * 10);
         switch(param1)
         {
            case 9030:
            case 9032:
               projectBaseCost = 300;
               break;
            case 9031:
               projectBaseCost = 900;
               break;
            case 9033:
               projectBaseCost = 500;
         }
         if(projectBaseCost > 0)
         {
            return Math.max(0,int(projectBaseCost * projectCostScale / 10000));
         }
         switch(param1)
         {
            case 4005:
               return 500;
            case 4008:
               return 800;
            case 4010:
               return 1000;
            case 4007:
            case 4011:
               return 1200;
            case 4006:
            case 4012:
               return 1500;
            default:
               var _loc3_:Object = getSkillData(param1);
               var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["info","consumeZqLevel"]);
               return _loc4_ * param2;
         }
      }
      
      public static function getSkillValue2(param1:int, param2:int) : int
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","value2Base"]);
         var _loc5_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","value2Level"]);
         return _loc4_ + _loc5_ * param2;
      }
      
      public static function getPetSkillProb(param1:int, param2:int) : Number
      {
         var _loc3_:Object = getPetSkillData(param1);
         var _loc4_:Number = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","trigger","probBase"]);
         var _loc5_:Number = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","trigger","probLevel"]);
         return int(_loc4_ + _loc5_ * param2);
      }
      
      public static function getPetBallObejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getPetSkillData(param1);
         if(!_loc3_)
         {
            return null;
         }
         var _loc4_:Object = null;
         if(_loc3_["ball"] != null)
         {
            _loc4_ = _loc3_["ball"];
         }
         return _loc4_;
      }
      
      public static function getCharLevelEffectObejct(param1:int, param2:int) : Object
      {
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc7_:* = undefined;
         var _loc8_:int = 0;
         var _loc3_:Object = getSkillData(param1);
         if(!_loc3_)
         {
            return null;
         }
         var _loc4_:Object = _loc3_["CharLevel"];
         if(_loc4_ != null)
         {
            _loc6_ = [];
            for(_loc7_ in _loc4_)
            {
               _loc6_.push(_loc7_);
            }
            if(_loc6_.length == 0)
            {
               return null;
            }
            _loc6_.sort(Array.NUMERIC);
            _loc8_ = int(_loc6_.length - 1);
            while(_loc8_ >= 0)
            {
               if(param2 >= _loc6_[_loc8_])
               {
                  _loc5_ = ObjectAccessor.getFromObject(_loc3_["CharLevel"],[_loc6_[_loc8_],"effect"]);
                  break;
               }
               _loc8_--;
            }
         }
         return _loc5_;
      }
      
      public static function getSkillRange(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","range"]);
      }
      
      public static function getSkillData(param1:int) : Object
      {
         var _loc2_:String = ImgUtil.getSkillNumName(param1);
         var _loc3_:String = ImgUtil.getSkillSetId(param1);
         var _loc4_:Object = ImgUtil.getImg(ImgType.Skill,_loc3_);
         return _loc4_["skill"][_loc2_];
      }
      
      public static function getSkillEffectType(param1:int) : String
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","type_attack","effect","type"]);
      }
      
      public static function getBallAfter(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["ball","ballAfter"]);
      }
      
      public static function getBallSpeed(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["ball","speed"]);
      }
      
      public static function getBallShowHitOnImpact(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["ball","showHitOnImpact"]);
      }
      
      public static function getSkillMaxRange(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:Number = ObjectAccessor.getFromObject(_loc2_,["info","desc","rangeBase"]);
         var _loc4_:Number = ObjectAccessor.getFromObject(_loc2_,["info","desc","rangeLevel"]);
         var _loc5_:int = ObjectAccessor.getFromObject(_loc2_,["info","desc","rangeMax"]);
         var _loc6_:int = 0;
         if(_loc3_ > 0)
         {
            _loc6_ = int(API.dataCenter.getSkillLevel(param1));
            if(_loc6_ < 1)
            {
               _loc6_ = 1;
            }
            _loc3_ += (param1 == Job0.feint10 ? _loc6_ : _loc6_ - 1) * _loc4_;
            if(_loc5_ > 0 && _loc3_ > _loc5_)
            {
               _loc3_ = _loc5_;
            }
            return Math.floor(_loc3_);
         }
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","maxRange"]);
      }
      
      public static function showSkillDetail(param1:int) : Boolean
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","showSkillDetail"]) == 1;
      }
      
      public static function getReverseEffectDirection(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","reverseEffectDirection"]);
      }
      
      public static function getSkillBuffType(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:String = ObjectAccessor.getFromObject(_loc2_,["info","type_attack","effect","type"]);
         var _loc4_:int = -1;
         switch(_loc3_)
         {
            case "add_atk":
               _loc4_ = CocoBuffStatType.ADD_ATK;
               break;
            case "add_def":
               _loc4_ = CocoBuffStatType.ADD_DEF;
         }
         return _loc4_;
      }
      
      public static function getPetSkillValue(param1:int, param2:int) : int
      {
         var _loc3_:Object = getPetSkillData(param1);
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","valueBase"]);
         var _loc5_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","valueLevel"]);
         return _loc4_ + _loc5_ * param2;
      }
      
      public static function getCharLevelHitObejct(param1:int, param2:int, param3:int) : Object
      {
         var _loc6_:Object = null;
         var _loc7_:Array = null;
         var _loc8_:* = undefined;
         var _loc9_:int = 0;
         var _loc4_:Object = getSkillData(param1);
         if(!_loc4_)
         {
            return null;
         }
         var _loc5_:Object = _loc4_["CharLevel"];
         if(_loc5_ != null)
         {
            _loc7_ = [];
            for(_loc8_ in _loc5_)
            {
               _loc7_.push(_loc8_);
            }
            if(_loc7_.length == 0)
            {
               return null;
            }
            _loc7_.sort(Array.NUMERIC);
            _loc9_ = int(_loc7_.length - 1);
            while(_loc9_ >= 0)
            {
               if(param3 >= _loc7_[_loc9_])
               {
                  _loc6_ = ObjectAccessor.getFromObject(_loc4_["CharLevel"],[_loc7_[_loc9_]]);
                  _loc6_ = getHitObjectFromSkillObj(_loc6_);
               }
               _loc9_--;
            }
         }
         return _loc6_;
      }
      
      public static function isSkillHitSymmetical(param1:int) : Boolean
      {
         var _loc2_:Object = SkillDataTool.getSkillData(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["hit","unsymm"]);
         return _loc3_ == 0;
      }
      
      public static function getBallsObejct(param1:int, param2:int) : Array
      {
         var _loc7_:* = undefined;
         var _loc8_:int = 0;
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Object = _loc3_["ball"];
         var _loc5_:Array = [];
         var _loc6_:Array = [];
         if(_loc4_ != null)
         {
            for(_loc7_ in _loc4_)
            {
               _loc6_.push(_loc7_);
            }
            _loc6_.sort(Array.NUMERIC);
            _loc8_ = 0;
            while(_loc8_ < _loc6_.length)
            {
               _loc5_.push(_loc4_[_loc6_[_loc8_]]);
               _loc8_++;
            }
         }
         return _loc5_;
      }
      
      public static function getSkillRate(param1:int, param2:int) : Number
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Object = ObjectAccessor.getFromObject(_loc3_,"info.type_attack.trigger");
         if(!_loc4_)
         {
            return 0;
         }
         return Number(_loc4_.probBase) + _loc4_.probLevel * param2;
      }
      
      public static function getSkillHasEffect(param1:int) : Boolean
      {
         var _loc2_:Object = getSkillData(param1);
         var _loc3_:Boolean = true;
         if(_loc2_["effect"] == null)
         {
            _loc3_ = false;
         }
         return _loc3_;
      }
      
      public static function getPetSkillEffectType(param1:int) : String
      {
         var _loc2_:Object = getPetSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","type_attack","effect","type"]);
      }
      
      public static function getKeyDownObejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getSkillData(param1);
         var _loc4_:Object = null;
         if(_loc3_["keydown"] != null)
         {
            _loc4_ = _loc3_["keydown"];
         }
         else if(ObjectAccessor.getFromObject(_loc3_,["level",param2,"keydown"]) != null)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc3_,["level",param2,"keydown"]);
         }
         return _loc4_;
      }
      
      public static function getSkillType(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","desc","skillType"]);
      }
      
      public static function getPetSkillMobCount(param1:int) : int
      {
         var _loc2_:Object = getPetSkillData(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","desc","target"]);
         switch(_loc3_)
         {
            case 1:
               return 1;
            case 2:
               return 99;
            default:
               return 0;
         }
      }
      
      public static function getPetSkillValue2(param1:int, param2:int) : int
      {
         var _loc3_:Object = getPetSkillData(param1);
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","value2Base"]);
         var _loc5_:int = ObjectAccessor.getFromObject(_loc3_,["info","type_attack","effect","value2Level"]);
         return _loc4_ + _loc5_ * param2;
      }
      
      public static function getPetSkillAttr(param1:int) : Object
      {
         var _loc2_:Object = getPetSkillData(param1);
         var _loc3_:String = ObjectAccessor.getFromObject(_loc2_,["info","type_attr","type"]);
         var _loc4_:int = ObjectAccessor.getFromObject(_loc2_,["info","type_attr","valueLevel"]);
         return {
            "type":_loc3_,
            "value":_loc4_
         };
      }
      
      public static function getSkillReqZQ(param1:int, param2:int) : int
      {
         return SkillReqTable.getSkillReqBreath(param2,param1);
      }
      
      public static function getSkillReqBanggong(param1:int) : int
      {
         var _loc2_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","open","reqBangGong"]);
      }
      
      public static function getTileData(param1:int, param2:int) : Object
      {
         var _loc4_:Object = null;
         var _loc3_:Object = getSkillData(param1);
         if(_loc3_["tile"] != null)
         {
            _loc4_ = _loc3_["tile"];
         }
         return _loc4_;
      }
      
      public static function getBallObejct(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getSkillData(param1);
         if(!_loc3_)
         {
            return null;
         }
         var _loc4_:Object = null;
         if(ObjectAccessor.getFromObject(_loc3_,["level",param2,"ball"]) != null)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc3_,["level",param2,"ball"]);
         }
         else if(_loc3_["ball"] != null)
         {
            _loc4_ = _loc3_["ball"];
         }
         return _loc4_;
      }
      
      public static function getHitAfter(param1:int, param2:int = 0) : int
      {
         var _loc3_:Object = getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc3_,["hit",param2,"hitAfter"]);
      }
   }
}

