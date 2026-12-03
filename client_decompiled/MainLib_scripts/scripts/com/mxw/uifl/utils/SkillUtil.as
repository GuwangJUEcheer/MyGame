package com.mxw.uifl.utils
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   
   public class SkillUtil
   {
      
      public static const TYPE_ACTIVE:int = 0;
      
      public static const TYPE_PASSIVIZE:int = 1;
      
      public function SkillUtil()
      {
         super();
      }
      
      public static function formatPetSkillInfo(param1:Object) : Object
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc2_:Object = {};
         _loc2_.id = param1.id;
         _loc2_.name = param1.name;
         _loc2_.desc = "";
         if(param1.isStudied)
         {
            _loc2_.desc += "<br/><font color=\"#66ff00\">" + CN.replaceString(CN.SKILL_TOOLTIP_CUR_FLOOR,param1.floor);
            if(param1.type == TYPE_ACTIVE)
            {
               _loc2_.desc += "<br/>" + CN.SKILL_TOOLTIP_CD + param1.coolDownSecond + "<br/>" + CN.SKILL_TOOLTIP_USE_MP + param1.reqMp + "</font>";
            }
            else
            {
               _loc2_.desc += "<br/>" + CN.SKILL_TOOLTIP_PASSIVIZE;
            }
         }
         else
         {
            _loc2_.desc += "<font color=\"#ff0000\">" + CN.SKILL_TOOLTIP_NOT_STUDY + "</font><br/><br/><br/>";
         }
         _loc2_.desc += "<br/><font color=\"#ffffff\">" + CN.SKILL_TOOLTIP_DESC + "</font>" + "<br/><font color=\"#FF9203\">" + param1.effectInstruction + "</font>";
         if(!param1.isStudied)
         {
            _loc3_ = StringTool.getItemStringObject(param1.studyReqSkillId);
            _loc4_ = "";
            if(Boolean(_loc3_) && Boolean(_loc3_) && _loc3_.hasOwnProperty("name"))
            {
               _loc4_ = "《" + _loc3_.name + "》";
            }
            _loc2_.desc += "<br/><font color=\"#ffffff\">" + CN.SKILL_TOOLTIP_STUDY + "</font>" + "<br/><font color=\"#66ff00\">" + CN.SKILL_TOOLTIP_REQ_CHAR_LEVEL + param1.studyReqLevel + "<br/>" + CN.SKILL_TOOLTIP_REQ_SKILL_BOOK + _loc4_ + "</font>";
         }
         return _loc2_;
      }
      
      public static function formatSkillInfo(param1:Object) : Object
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc2_:Object = {};
         _loc2_.id = param1.id;
         _loc2_.name = param1.name;
         _loc2_.desc = "";
         if(Boolean(param1.isStudied) && !param1.isShouLiJianSkill)
         {
            _loc2_.desc += "<font color=\"#66ff00\">" + CN.replaceString(CN.SKILL_TOOLTIP_CUR_FLOOR,param1.floor);
            if(param1.type == TYPE_ACTIVE)
            {
               if(!param1.notUpgradable)
               {
                  _loc2_.desc += "<br/>" + CN.SKILL_TOOLTIP_PRACTISE + param1.upgradeCurrentBreath + "/" + param1.upgradeReqTotalBreath;
               }
               _loc2_.desc += "<br/>" + CN.SKILL_TOOLTIP_CD + param1.coolDownSecond;
               if(param1.reqZQ)
               {
                  _loc2_.desc += "<br/>" + CN.SKILL_TOOLTIP_USE_MP + param1.reqZQ + CN.CHARACTOR_BREATH + "</font>";
               }
               else
               {
                  _loc2_.desc += "<br/>" + CN.SKILL_TOOLTIP_USE_MP + param1.reqMp + "</font>";
               }
            }
            else
            {
               _loc2_.desc += "<br/>" + CN.SKILL_TOOLTIP_PASSIVIZE;
            }
         }
         else if(param1.isShouLiJianSkill)
         {
            _loc2_.desc += "<font color=\"#00ff00\">" + CN.SKILL_TOOLTIP_CD + param1.coolTime / 1000 + CN.COPY_FINISH_WINDOW_SECOND + "</font><br/><br/><br/>";
         }
         else
         {
            _loc2_.desc += "<font color=\"#ff0000\">" + CN.SKILL_TOOLTIP_NOT_STUDY + "</font><br/><br/><br/>";
         }
         _loc2_.desc += "<br/><font color=\"#ffffff\">" + CN.SKILL_TOOLTIP_DESC + "</font>" + "<br/><font color=\"#FF9203\">" + param1.effectInstruction + "</font>";
         if(param1.id != 0)
         {
            if(Boolean(param1.isStudied) && Boolean(param1.teshuSkill))
            {
               if(param1.floor < 100)
               {
                  _loc2_.desc += "<br/><font color=\"#ffffff\">" + CN.SKILL_TOOLTIP_UPGRADE + "</font>" + "<br/><font color=\"#66ff00\">" + CN.SKILL_TOOLTIP_REQ_CHAR_LEVEL + param1.upgradeReqLevel + "<br/>" + CN.SKILL_TOOLTIP_REQ_COIN + param1.upgradeReqCoin + "<br/>" + CN.SKILL_TOOLTIP_REQ_BREATH + (param1.upgradeReqTotalBreath - param1.upgradeCurrentBreath) + "</font>";
               }
            }
            else
            {
               _loc3_ = StringTool.getItemStringObject(param1.studyReqSkillId);
               _loc4_ = Boolean(_loc3_) && Boolean(_loc3_.name) ? _loc3_.name : "";
               if(Boolean(_loc3_) && Boolean(_loc3_.name))
               {
                  _loc5_ = "";
                  if(param1.studyReqMai)
                  {
                     _loc5_ = "<br/>" + CN.replaceString(CN.SKILL_TOOLTIP_REQ_MAI,param1.studyReqMai > 8 ? "里·" + (param1.studyReqMai - 8) : param1.studyReqMai);
                  }
                  _loc2_.desc += "<br/><font color=\"#ffffff\">" + CN.SKILL_TOOLTIP_STUDY + "</font>" + "<br/><font color=\"#66ff00\">" + CN.SKILL_TOOLTIP_REQ_CHAR_LEVEL + param1.studyReqLevel + "<br/>" + CN.SKILL_TOOLTIP_REQ_SKILL_BOOK + "《" + _loc4_ + "》" + _loc5_ + "</font>" + "<br/><font color=\"#FF9203\">" + param1.studyReqInstruction + "</font>";
               }
            }
         }
         return _loc2_;
      }
   }
}

