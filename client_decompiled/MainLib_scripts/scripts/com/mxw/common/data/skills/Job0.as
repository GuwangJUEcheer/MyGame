package com.mxw.common.data.skills
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.game.ui.UI;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import flash.utils.getTimer;
   
   public class Job0
   {
      
      public static var Mob8026:int;
      
      public static var Mob8028:int;
      
      public static var Mob8027:int;
      
      public static var Debuff1:int = 2000;
      
      public static var Debuff2:int = 2001;
      
      public static var Debuff3:int = 2002;
      
      public static var Debuff4:int = 2003;
      
      public static var Debuff5:int = 2004;
      
      public static var Def1:int = 2010;
      
      public static var Def2:int = 2011;
      
      public static var Def3:int = 2012;
      
      public static var Def4:int = 2013;
      
      public static var Def5:int = 2014;
      
      public static var LunHuiYan1:int = 2020;
      
      public static var LunHuiYan2:int = 2021;
      
      public static var LunHuiYan3:int = 2022;
      
      public static var LunHuiYan4:int = 2023;
      
      public static var LunHuiYan5:int = 2024;
      
      public static var HEAL1:int = 3000;
      
      public static var HEAL2:int = 3001;
      
      public static var AddAttack:int = 3002;
      
      public static var AddDefence:int = 3003;
      
      public static var darkSight:int = 3004;
      
      public static var deDarkSight:int = 3005;
      
      public static var flashJump:int = 3006;
      
      public static var flashMove:int = 3007;
      
      public static var ProbAttack1:int = 1002001;
      
      public static var ProbAttack2:int = 1002002;
      
      public static var ProbAttack3:int = 1002003;
      
      public static var ProbDefence1:int = 1003001;
      
      public static var ProbDefence2:int = 1003002;
      
      public static var ProbDefence3:int = 1003003;
      
      public static var Passive1:int = 1000;
      
      public static var Passive2:int = 1001;
      
      public static var Passive3:int = 1002;
      
      public static var Passive4:int = 1003;
      
      public static var Passive5:int = 1004;
      
      public static var Passive6:int = 1005;
      
      public static var FamilyAcv1:int = 3110;
      
      public static var FamilyPsv1:int = 3111;
      
      public static var FamilyAcv2:int = 3120;
      
      public static var FamilyPsv2:int = 3121;
      
      public static var FamilyAcv3:int = 3130;
      
      public static var FamilyPsv3:int = 3131;
      
      public static var FamilyAcv4:int = 3140;
      
      public static var FamilyPsv4:int = 3141;
      
      public static var autoBuff1:int = AddAttack;
      
      public static var autoBuff2:int = AddDefence;
      
      public static var autoBuff3:int = Job0.couple5;
      
      public static var mobAttack:int = 8000;
      
      public static var mobAttack1:int = 8001;
      
      public static var mobAttack2:int = 8002;
      
      public static var mobAttack3:int = 8003;
      
      public static const SpecialSkill1:int = 9029;
      
      public static const SpecialSkill2:int = 9030;
      
      public static const SpecialSkill3:int = 9031;
      
      public static const SpecialSkill4:int = 9032;
      
      public static const SpecialSkill5:int = 9033;
      
      public static var summon:int = 8100;
      
      public static var summonSelf:int = 8101;
      
      public static var JINSHU_ADD_AVD:int = 3201;
      
      public static var JINSHU_ADD_BSK:int = 3202;
      
      public static var JINSHU_ADD_ATK_SPEED:int = 3203;
      
      public static var JINSHU_YUE_DU:int = 3204;
      
      public static var JINSHU_TIAN_ZHAO:int = 3205;
      
      public static var feint6:int = 4005;
      
      public static var feint7:int = 4006;
      
      public static var feint8:int = 4007;
      
      public static var feint9:int = 4008;
      
      public static var feint10:int = 4009;
      
      public static var feint11:int = 4010;
      
      public static var feint12:int = 4011;
      
      public static var feint13:int = 4012;
      
      public static var couple1:int = 3301;
      
      public static var couple2:int = 3302;
      
      public static var couple3:int = 3303;
      
      public static var couple4:int = 3304;
      
      public static var couple5:int = 3305;
      
      public static var couple6:int = 3306;
      
      public static var dantian1:int = 3331;
      
      public static var dantian2:int = 3332;
      
      public static var dantian3:int = 3333;
      
      public static var dantian4:int = 3334;
      
      public static var dantian5:int = 3335;
      
      public static var dantian6:int = 3336;
      
      public static var dantian7:int = 3337;
      
      public static var dantian8:int = 3338;
      
      public static var buff_invincible:int = 5000;
      
      public static var buff_invincible2:int = 5001;
      
      public static var ShenQi_LeiLie:int = 9000;
      
      public static var ShenQi_FengYin:int = 9001;
      
      public static var SLJ_SLOW:int = 9100;
      
      public static var SLJ_ATK_SLOW:int = 9101;
      
      public static var SLJ_DMG_1:int = 9102;
      
      public static var SLJ_DMG_2:int = 9103;
      
      public static var SLJ_DMG_3:int = 9104;
      
      public static var SLJ_DMG_4:int = 9105;
      
      public static var SLJ_EFFECT:int = 9200;
      
      public static var SLJ_EFFECT2:int = 9201;
      
      public static var MuVsXiaoBuff:int = 9500;
      
      public static var LianZhanBuff:int = 9000001;
      
      public static var XueJiBanBuff1:int = 9000020;
      
      public static var XueJiBanBuff2:int = 9000021;
      
      public static const Monster_not_support_skills:Array = [Passive1,Passive2,Passive3,Passive4,Passive5,Passive6,FamilyPsv1,FamilyPsv2,FamilyPsv3,ProbAttack1,ProbAttack2,ProbAttack3,ProbDefence1,ProbDefence2,ProbDefence3,Def1,Def2,Def3,Def4,Def5,darkSight,deDarkSight,flashJump,flashMove,JINSHU_ADD_AVD,JINSHU_ADD_ATK_SPEED,JINSHU_ADD_BSK,JINSHU_TIAN_ZHAO,JINSHU_YUE_DU,couple1,couple2,couple3,couple4,couple5,couple6];
      
      public static var Mob8001:int = 8001;
      
      public static var Mob8002:int = 8002;
      
      public static var Mob8003:int = 8003;
      
      public static var Mob8004:int = 8004;
      
      public static var Mob8005:int = 8004;
      
      public static var Mob8006:int = 8004;
      
      public static var Mob8007:int = 8004;
      
      public static var Mob8008:int = 8004;
      
      public static var Mob8009:int = 8004;
      
      public static var Mob8010:int = 8004;
      
      public static var Mob8011:int = 8004;
      
      public static var Mob8012:int = 8004;
      
      public static var Mob8013:int = 8004;
      
      public static var Mob8014:int = 8014;
      
      public static var Mob8015:int = 8015;
      
      public static var Mob8016:int = 8016;
      
      public static var Mob8017:int = 8017;
      
      public static var Mob8018:int = 8018;
      
      public static var Mob8019:int = 8019;
      
      public static var Mob8020:int = 8020;
      
      public static var Mob8021:int = 8021;
      
      public static var Mob8022:int = 8022;
      
      public static var Mob8023:int = 8023;
      
      public static var Mob8024:int = 1;
      
      public static var Mob8025:int = 1;
      
      public static var Mob8201:int = 8201;
      
      public static var Mob8202:int = 8202;
      
      public static var Mob8203:int = 8203;
      
      public static var Mob8204:int = 8204;
      
      public static var attackCount:int = 0;
      
      public static var damageCount:int = 0;
      
      public static var startTimer:int = 0;
      
      public static var lastTickTime:int = 0;
      
      public function Job0()
      {
         super();
      }
      
      public static function isJobSkill(param1:int) : Boolean
      {
         if(param1 == Passive1 || param1 == Passive2 || param1 == Passive3 || param1 == Passive4 || param1 == Passive5 || param1 == Passive6 || param1 == Job100.Attack1 || param1 == Job100.Attack2 || param1 == Job100.Attack3 || param1 == Job200.Attack1 || param1 == Job200.Attack2 || param1 == Job200.Attack3 || param1 == Job300.Attack1 || param1 == Job300.Attack2 || param1 == Job300.Attack3 || param1 == Job400.Attack1 || param1 == Job400.Attack2 || param1 == Job400.Attack3 || param1 == ProbDefence1 || param1 == ProbDefence2 || param1 == ProbDefence3 || param1 == ProbAttack1 || param1 == ProbAttack2 || param1 == ProbAttack3)
         {
            return true;
         }
         return false;
      }
      
      public static function getSkillSpeak(param1:int) : String
      {
         var _loc2_:String = "";
         switch(param1)
         {
            case Mob8201:
               _loc2_ = LangUtilCore.get("MONSTER_SPEAK_ADD_ATK");
               break;
            case Mob8202:
               _loc2_ = LangUtilCore.get("MONSTER_SPEAK_IGNORE_DEF");
               break;
            case Mob8203:
               _loc2_ = LangUtilCore.get("MONSTER_SPEAK_DAMAGE_REFLECT");
               break;
            case Mob8204:
               _loc2_ = LangUtilCore.get("MONSTER_SPEAK_DAMAGE_REDUCE");
         }
         return _loc2_;
      }
      
      public static function startTest() : void
      {
         startTimer = getTimer();
         attackCount = 0;
         damageCount = 0;
      }
      
      public static function isSpeakSkill(param1:int) : Boolean
      {
         if(param1 == Mob8201 || param1 == Mob8202 || param1 == Mob8203 || param1 == Mob8204)
         {
            return true;
         }
         return false;
      }
      
      public static function isWorldSkill(param1:int) : Boolean
      {
         switch(param1)
         {
            case Job0.HEAL1:
            case Job0.HEAL2:
            case Job0.AddAttack:
            case Job0.AddDefence:
            case Job0.flashJump:
            case Job0.flashMove:
            case Job0.Debuff1:
            case Job0.Debuff2:
            case Job0.Debuff5:
            case Job0.Debuff4:
            case Job0.Debuff3:
            case Job0.darkSight:
            case Job0.Def1:
            case Job0.Def2:
            case Job0.Def5:
            case Job0.Def4:
            case Job0.Def3:
            case Job0.deDarkSight:
               return true;
            default:
               return false;
         }
      }
      
      public static function isExpendZq(param1:int) : Boolean
      {
         return param1 == JINSHU_ADD_AVD || param1 == JINSHU_ADD_BSK || param1 == JINSHU_ADD_ATK_SPEED || param1 == JINSHU_YUE_DU || param1 == JINSHU_TIAN_ZHAO || param1 == feint6 || param1 == feint7 || param1 == feint8 || param1 == feint9 || param1 == feint10 || param1 == feint11 || param1 == feint12 || param1 == feint13;
      }
      
      public static function isCoupleSkill(param1:int) : Boolean
      {
         return param1 == couple1 || param1 == couple2 || param1 == couple3 || param1 == couple4 || param1 == couple5 || param1 == couple6;
      }
      
      public static function isCloseAttackSkill(param1:int) : Boolean
      {
         switch(param1)
         {
            case 0:
            case Job100.Attack1:
            case Job200.Attack1:
            case Job300.Attack1:
            case Job400.Attack1:
               return true;
            default:
               return false;
         }
      }
      
      public static function isSkillJinShu(param1:int) : Boolean
      {
         return param1 == JINSHU_ADD_AVD || param1 == JINSHU_ADD_BSK || param1 == JINSHU_ADD_ATK_SPEED || param1 == JINSHU_YUE_DU || param1 == JINSHU_TIAN_ZHAO || param1 == feint6 || param1 == feint7 || param1 == feint8 || param1 == feint9 || param1 == feint10 || param1 == feint11 || param1 == feint12 || param1 == feint13;
      }
      
      public static function showResult() : void
      {
         var _loc1_:int = getTimer() - startTimer;
         if(attackCount == 0 || damageCount == 0)
         {
            return;
         }
         var _loc2_:String = "共释放了" + attackCount + "次技能，平均时间：" + (_loc1_ / attackCount / 1000).toFixed(2);
         var _loc3_:String = "共造成了" + damageCount + "次伤害，平均时间：" + (_loc1_ / damageCount / 1000).toFixed(2);
         API.ui.content.noticePnl.addNotice("统计：\r\n" + _loc2_ + "\r\n" + _loc3_);
      }
      
      public static function getGlobalTriggeredAttackSkills() : Array
      {
         return [dantian3,dantian4,dantian6];
      }
      
      public static function tick() : void
      {
         if(Boolean(startTimer) && getTimer() - lastTickTime > 10 * 1000)
         {
            showResult();
            lastTickTime = getTimer();
         }
      }
      
      public static function isSkillForbiden(param1:int) : Boolean
      {
         if(API.map.nowJinChuFuBen)
         {
            UI.getInstance().addNotice(LangUtilCore.get("WARNING_NOT_SKILL_MAP"));
            return true;
         }
         if((API.map.nowInKuaFu || API.map.nowIn3v3 || API.map.nowInKaoShi || MuYeDaZhanManager.getInstance().isInMuYeDaZhan || Boolean(API.map.nowInMuVsXiao)) && Job0.isRangeSkill(param1))
         {
            UI.getInstance().addNotice(LangUtilCore.get("WARNING_NOT_SKILL_MAP"));
            return true;
         }
         if(Boolean(API.map.nowInJingji) && (Job0.isSkillJinShu(param1) || param1 == 3004))
         {
            UI.getInstance().addNotice(LangUtilCore.get("WARNING_NOT_SKILL_MAP"));
            return true;
         }
         if(Boolean(API.map.nowInKaoShi) && param1 == 3004)
         {
            UI.getInstance().addNotice(LangUtilCore.get("WARNING_NOT_SKILL_MAP"));
            return true;
         }
         if(param1 == Job0.couple6 || param1 == Job0.couple1)
         {
            if(Boolean(API.map.nowInCopy) || Boolean(API.map.nowInZhanChang) || Boolean(API.map.nowInKuaFu) || Boolean(API.map.nowInNotFindPathMap))
            {
               UI.getInstance().addNotice(LangUtilCore.get("WARNING_NOT_SKILL_MAP"));
               return true;
            }
         }
         if((param1 == Job0.flashJump || param1 == Job0.flashMove) && Boolean(API.map.nowInNotFindPathMap))
         {
            UI.getInstance().addNotice(LangUtilCore.get("WARNING_NOT_SKILL_MAP"));
            return true;
         }
         if((param1 == Job0.couple1 || param1 == Job0.couple6 || param1 == Job0.flashJump || param1 == Job0.flashMove || param1 == Job0.darkSight) && HuSongQuestManager.getInstance().isInHuSong)
         {
            UI.getInstance().addNotice(LangUtil.get("HUSONG_ENBLE_TXT"));
            return true;
         }
         return false;
      }
      
      public static function isBuffSkill(param1:int) : Boolean
      {
         return param1 == AddAttack || param1 == AddDefence || param1 == flashMove || param1 == flashJump || param1 == HEAL1 || param1 == HEAL2 || param1 == Job0.LunHuiYan1 || param1 == Job0.LunHuiYan2;
      }
      
      public static function isFamilySkill(param1:int) : Boolean
      {
         return int(param1 / 100) == 31;
      }
      
      public static function isRangeSkill(param1:int) : Boolean
      {
         return param1 == Job100.Attack3 || param1 == Job200.Attack3 || param1 == Job300.Attack3 || param1 == Job400.Attack3 || param1 == Job0.FamilyAcv2 || param1 == Job0.FamilyAcv3 || param1 == Job0.feint10 || param1 == Job0.feint11 || param1 == Job0.feint12;
      }
      
      public static function isShenQiSkill(param1:int) : Boolean
      {
         return param1 == ShenQi_FengYin || param1 == ShenQi_LeiLie;
      }
      
      public static function isProbSkill(param1:int) : Boolean
      {
         return param1 == ProbAttack1 || param1 == ProbAttack2 || param1 == ProbAttack3;
      }
   }
}

