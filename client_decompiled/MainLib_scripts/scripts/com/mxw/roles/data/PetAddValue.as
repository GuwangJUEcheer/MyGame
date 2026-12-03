package com.mxw.roles.data
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.item.CocoPet;
   import com.mxw.roles.numericalValue.CharacterAttribute;
   import com.mxw.roles.numericalValue.FightValue;
   import com.mxw.uifl.controls.pet.PetManager;
   
   public class PetAddValue
   {
      
      public var jie:int;
      
      public var skillMengHuanDu:int = 100;
      
      public var maxExp:int;
      
      public var maxPotential:int;
      
      public var qianLiMengHuanDu:int = 100;
      
      private var _equipAddValue:CharacterAttribute;
      
      private var _petData:CocoPet;
      
      public var totalMengHuanDu:int = 100;
      
      private var _skillAddValue:CharacterAttribute;
      
      public var price:int;
      
      public var totalZhuFu:int = 2000;
      
      public var faithTotal:int;
      
      public var wuXingMengHuanDu:int = 100;
      
      public var lingZhuMengHuanDu:int = 100;
      
      public var weatherRate:Number;
      
      private var _mengHuanDu:Number;
      
      public var detailName:String;
      
      public function PetAddValue(param1:CocoPet)
      {
         super();
         this._petData = param1;
         if(this._petData)
         {
            this.initData();
         }
      }
      
      public static function caculatePetPrice(param1:CocoPet) : int
      {
         var _loc2_:int = param1.potentialRealApAtk + param1.potentialRealApDef + param1.potentialRealApDex + param1.potentialRealApStr;
         return Math.floor(_loc2_ + param1.savvy + param1.skills.length * 50);
      }
      
      public static function getPetCarryLevel(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","carryLevel"]);
         return _loc3_ ? _loc3_ : 0;
      }
      
      public static function getPetMaxPotential(param1:int, param2:int) : int
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.Pet,param1);
         return ObjectAccessor.getFromObject(_loc3_,["info","potential","values","apt" + param2,"max"]);
      }
      
      public static function caculateAttack(param1:int, param2:int) : int
      {
         if(param1 > 1400)
         {
            param1 = param1 * 0.82 + 213;
         }
         var _loc3_:int = (2 * param1 / 300 + 0.003) * param2 + 0.0000388 * Math.pow(param1,2) + 0.018 * param1 - 0.231;
         return _loc3_ < 1 ? 1 : _loc3_;
      }
      
      public static function caculateSkillMengHuandu(param1:CocoPet) : Number
      {
         return param1.skills.length / 8 / 10;
      }
      
      public static function getMoveSpeed(param1:CocoPet) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1.itemId);
         return int(ObjectAccessor.getFromObject(_loc2_,["info","speed","apt" + param1.aptitude,"wlkSpeed"]));
      }
      
      public static function caculateBaoJi(param1:int, param2:int) : int
      {
         if(param1 > 1000)
         {
            param1 = param1 * 0.5 + 500;
         }
         var _loc3_:int = (0.0005 * param1 - 0.004) * param2 + 0.0000121 * Math.pow(param1,2) - 0.007 * param1 + 5.634;
         return _loc3_ < 1 ? 1 : _loc3_;
      }
      
      public static function getAttackSpeed(param1:CocoPet) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1.itemId);
         return int(ObjectAccessor.getFromObject(_loc2_,["info","speed","apt" + param1.aptitude,"atkSpeed"]));
      }
      
      public static function getPetMaxZhuFu(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","maxZhuFu"]);
      }
      
      public static function getWeiShouName(param1:CocoPet) : String
      {
         return param1.name;
      }
      
      public static function caculateDefend(param1:int, param2:int) : int
      {
         if(param1 > 1400)
         {
            param1 = param1 * 0.772 + 346;
         }
         var _loc3_:int = (0.006 * param1 - 0.005) * param2 + 0.000032 * Math.pow(param1,2) + 0.008 * param1 + 0.905;
         return _loc3_ < 1 ? 1 : _loc3_;
      }
      
      public static function getWeatherRate(param1:int) : Number
      {
         var _loc2_:int = int(API.healHandler.weatherBuffType);
         if(_loc2_ == -1)
         {
            return 0;
         }
         var _loc3_:Object = ImgUtil.getImg(ImgType.Buff,"Weather");
         _loc3_ = ObjectAccessor.getFromObject(_loc3_,"" + _loc2_);
         if(StringTool.getPetType(param1) == 1)
         {
            return ObjectAccessor.getFromObject(_loc3_,"dog_rate");
         }
         if(StringTool.getPetType(param1) == 2)
         {
            return ObjectAccessor.getFromObject(_loc3_,"toad_rate");
         }
         if(StringTool.getPetType(param1) == 3)
         {
            return ObjectAccessor.getFromObject(_loc3_,"snake_rate");
         }
         return 0;
      }
      
      public static function getPetMaxFaith(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","faith"]);
      }
      
      public static function caculateDuck(param1:int, param2:int) : int
      {
         if(param1 > 1400)
         {
            param1 = param1 * 0.82 + 213;
         }
         var _loc3_:int = (2 * param1 / 300 + 0.003) * param2 + 0.0000388 * Math.pow(param1,2) + 0.018 * param1 - 0.231;
         return _loc3_ < 1 ? 1 : _loc3_;
      }
      
      public static function getPetMaxExp(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.PetCfg,"common");
         return ObjectAccessor.getFromObject(_loc2_,["expTable","" + param1]);
      }
      
      public static function caculateMengHuandu(param1:CocoPet) : Number
      {
         var _loc2_:Number = caculateWuXingMengHuandu(param1) + caculateQianLiMengHuandu(param1) + caculateSkillMengHuandu(param1) + caculateLingZhuMengHuandu(param1) / 100;
         if(_loc2_ > 1)
         {
            _loc2_ = 1;
         }
         return Number(_loc2_.toFixed(6));
      }
      
      public static function caculateQianLiMengHuandu(param1:CocoPet) : Number
      {
         return (param1.potentialRealApAtk + param1.potentialRealApDef + param1.potentialRealApDex + param1.potentialRealApStr) / (param1.potentialTotalApAtk + param1.potentialRealApDef + param1.potentialTotalApDex + param1.potentialTotalApStr) / 3;
      }
      
      public static function getPetDetailColorName(param1:CocoPet) : String
      {
         if(PetManager.getInstance().isWeiShouPet(param1.itemId))
         {
            return "<font color=\'#ff9100\'>" + param1.name + "</font>";
         }
         return "<font color=\'#" + PetAptitude.getApitudeColor(param1.aptitude).toString(16) + "\'>" + param1.name + "(" + PetAptitude.getApitudeName(param1.aptitude) + ")</font>";
      }
      
      public static function caculateLingZhuMengHuandu(param1:CocoPet) : Number
      {
         return param1.lingZhuNum;
      }
      
      public static function caculateMp(param1:int, param2:int) : int
      {
         if(param1 > 1400)
         {
            param1 = param1 * 0.649 + 508;
         }
         var _loc3_:int = (0.004 * param1 - 0.003) * param2 + 0.0000384 * Math.pow(param1,2) + 0.0191 * param1 - 1.232;
         return _loc3_ < 1 ? 1 : _loc3_;
      }
      
      public static function caculateWuXingMengHuandu(param1:CocoPet) : Number
      {
         return param1.savvy / 100 / 10;
      }
      
      public static function getPetJieValue(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","jie"]);
      }
      
      public static function getPetDetailName(param1:CocoPet) : String
      {
         if(PetManager.getInstance().isWeiShouPet(param1.itemId))
         {
            return param1.name;
         }
         return param1.name + "(" + PetAptitude.getApitudeName(param1.aptitude) + ")";
      }
      
      public static function caculateHp(param1:int, param2:int) : int
      {
         if(param1 > 1400)
         {
            param1 = param1 * 0.715 + 417;
         }
         var _loc3_:int = (0.02 * param1 - 0.002) * param2 + 0.00012 * Math.pow(param1,2) + 0.057 * param1 - 2.803;
         return _loc3_ < 1 ? 1 : _loc3_;
      }
      
      public function get moveSpeedMengHuan() : int
      {
         var _loc1_:int = getMoveSpeed(this._petData);
         _loc1_ = (_loc1_ + this._skillAddValue.walkSpeed) * this._mengHuanDu;
         return Math.floor(_loc1_ < 1 ? 1 : _loc1_);
      }
      
      public function get hp() : int
      {
         var _loc1_:int = caculateHp(this._petData.potentialRealApStr,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.MHPR * _loc1_ / 100 + this._equipAddValue.MHP);
      }
      
      public function get potentialApDexTitle() : String
      {
         return this.getPotentialTitle(this.maxPotential,this._petData.potentialTotalApDex,this._petData.potentialRealApDex);
      }
      
      public function get maxHp() : int
      {
         var _loc1_:int = caculateHp(this._petData.potentialTotalApStr,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.MHPR * _loc1_ / 100 + this._equipAddValue.MHP);
      }
      
      public function get hpMengHuan() : int
      {
         var _loc1_:int = caculateHp(this._petData.potentialRealApStr,this._petData.level);
         _loc1_ = (_loc1_ + this._skillAddValue.MHPR * _loc1_ / 100) * this._mengHuanDu;
         return Math.floor(_loc1_ < 1 ? 1 : _loc1_);
      }
      
      public function get mp() : int
      {
         var _loc1_:int = caculateMp(this._petData.potentialRealApStr,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.MMPR * _loc1_ / 100 + this._equipAddValue.MMP);
      }
      
      public function get maxMp() : int
      {
         var _loc1_:int = caculateMp(this._petData.potentialTotalApStr,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.MMPR * _loc1_ / 100 + this._equipAddValue.MMP);
      }
      
      public function get potentialApAtkTitle() : String
      {
         return this.getPotentialTitle(this.maxPotential,this._petData.potentialTotalApAtk,this._petData.potentialRealApAtk);
      }
      
      public function get mpMengHuan() : int
      {
         var _loc1_:int = caculateMp(this._petData.potentialRealApStr,this._petData.level);
         _loc1_ = (_loc1_ + this._skillAddValue.MMPR * _loc1_ / 100) * this._mengHuanDu;
         return Math.floor(_loc1_ < 1 ? 1 : _loc1_);
      }
      
      public function get defend() : int
      {
         var _loc1_:int = caculateDefend(this._petData.potentialRealApDef,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.DEFR * _loc1_ / 100 + this._equipAddValue.DEF);
      }
      
      public function get duck() : int
      {
         var _loc1_:int = caculateDuck(this._petData.potentialRealApDex,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.AVDR * _loc1_ / 100 + this._equipAddValue.AVD);
      }
      
      public function get maxDefend() : int
      {
         var _loc1_:int = caculateDefend(this._petData.potentialTotalApDef,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.DEFR * _loc1_ / 100 + this._equipAddValue.DEF);
      }
      
      public function get potentialApStrTitle() : String
      {
         return this.getPotentialTitle(this.maxPotential,this._petData.potentialTotalApStr,this._petData.potentialRealApStr);
      }
      
      public function get maxDuck() : int
      {
         var _loc1_:int = caculateDuck(this._petData.potentialTotalApDex,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.AVDR * _loc1_ / 100 + this._equipAddValue.AVD);
      }
      
      public function get defendMengHuan() : int
      {
         var _loc1_:int = caculateDefend(this._petData.potentialRealApDef,this._petData.level);
         _loc1_ = (_loc1_ + this._skillAddValue.DEFR * _loc1_ / 100) * this._mengHuanDu;
         return Math.floor(_loc1_ < 1 ? 1 : _loc1_);
      }
      
      public function get duckMengHuan() : int
      {
         var _loc1_:int = caculateDuck(this._petData.potentialRealApDex,this._petData.level);
         _loc1_ = (_loc1_ + this._skillAddValue.AVDR * _loc1_ / 100) * this._mengHuanDu;
         return Math.floor(_loc1_ < 1 ? 1 : _loc1_);
      }
      
      public function get maxAttack() : int
      {
         var _loc1_:int = caculateAttack(this._petData.potentialTotalApAtk,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.ATKR * _loc1_ / 100 + this._equipAddValue.ATK);
      }
      
      public function get attack() : int
      {
         var _loc1_:int = caculateAttack(this._petData.potentialRealApAtk,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.ATKR * _loc1_ / 100 + this._equipAddValue.ATK);
      }
      
      public function get attackMengHuan() : int
      {
         var _loc1_:int = caculateAttack(this._petData.potentialRealApAtk,this._petData.level);
         _loc1_ = (_loc1_ + this._skillAddValue.ATKR * _loc1_ / 100) * this._mengHuanDu;
         return Math.floor(_loc1_ < 1 ? 1 : _loc1_);
      }
      
      private function getPotentialTitle(param1:int, param2:int, param3:int) : String
      {
         var _loc4_:int = 0;
         if(param1 < param2)
         {
            _loc4_ = param2 - param1;
            return param3 - _loc4_ + "+" + _loc4_ + "/" + param1 + "+" + _loc4_;
         }
         return "";
      }
      
      private function initData() : void
      {
         this.updateWeather();
         this._mengHuanDu = caculateMengHuandu(this._petData);
         this.wuXingMengHuanDu = caculateWuXingMengHuandu(this._petData) * 100;
         this.qianLiMengHuanDu = caculateQianLiMengHuandu(this._petData) * 100;
         this.skillMengHuanDu = caculateSkillMengHuandu(this._petData) * 100;
         this.lingZhuMengHuanDu = caculateLingZhuMengHuandu(this._petData);
         this.price = PetAddValue.caculatePetPrice(this._petData);
         this.maxPotential = PetAddValue.getPetMaxPotential(this._petData.itemId,this._petData.aptitude);
         this.maxExp = PetAddValue.getPetMaxExp(this._petData.level);
         this.faithTotal = PetAddValue.getPetMaxFaith(this._petData.itemId);
         this.detailName = PetAddValue.getPetDetailName(this._petData);
         this.totalZhuFu = PetAddValue.getPetMaxZhuFu(this._petData.itemId);
         this.jie = PetAddValue.getPetJieValue(this._petData.itemId);
         this._skillAddValue = FightValue.computePetPsvSkillAttribute(this._petData.skills);
         this._equipAddValue = FightValue.computePetEqpAttribute(this._petData.equips);
      }
      
      public function get mengHuanDu() : int
      {
         return this.wuXingMengHuanDu + this.qianLiMengHuanDu + this.skillMengHuanDu + this.lingZhuMengHuanDu;
      }
      
      public function get attackSpeed() : int
      {
         var _loc1_:int = getAttackSpeed(this._petData);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.attackSpeedR * _loc1_ / 100 + this._equipAddValue.attackSpeed);
      }
      
      public function get potentialApDefTitle() : String
      {
         return this.getPotentialTitle(this.maxPotential,this._petData.potentialTotalApDef,this._petData.potentialRealApDef);
      }
      
      public function get petData() : CocoPet
      {
         return this._petData;
      }
      
      public function get attackSpeedMengHuan() : int
      {
         var _loc1_:int = getAttackSpeed(this._petData);
         _loc1_ = (_loc1_ + this._skillAddValue.attackSpeed) * this._mengHuanDu;
         return Math.floor(_loc1_ < 1 ? 1 : _loc1_);
      }
      
      public function get maxBaoJi() : int
      {
         var _loc1_:int = caculateBaoJi(this._petData.potentialTotalApDex,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.BSKR * _loc1_ / 100 + this._equipAddValue.BSK);
      }
      
      public function get baoJi() : int
      {
         var _loc1_:int = caculateBaoJi(this._petData.potentialRealApDex,this._petData.level);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.BSKR * _loc1_ / 100 + this._equipAddValue.BSK);
      }
      
      public function updateWeather() : void
      {
         if(this._petData)
         {
            this.weatherRate = PetAddValue.getWeatherRate(this._petData.itemId);
         }
      }
      
      public function get baoJiMengHuan() : int
      {
         var _loc1_:int = caculateBaoJi(this._petData.potentialRealApDex,this._petData.level);
         _loc1_ = (_loc1_ + this._skillAddValue.BSKR * _loc1_ / 100) * this._mengHuanDu;
         return Math.floor(_loc1_ < 1 ? 1 : _loc1_);
      }
      
      public function get moveSpeed() : int
      {
         var _loc1_:int = getMoveSpeed(this._petData);
         return Math.floor(Math.ceil(_loc1_ * (100 + this.weatherRate) / 100) + this._skillAddValue.walkSpeedR * _loc1_ / 100 + this._equipAddValue.walkSpeed);
      }
   }
}

