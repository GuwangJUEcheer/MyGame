package com.mxw.roles.mobAttack
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.PicTool;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   import flash.display.Graphics;
   import flash.geom.Rectangle;
   
   public class MobAttackTool
   {
      
      public function MobAttackTool()
      {
         super();
      }
      
      public static function getSkillAttackAfter(param1:int, param2:int) : int
      {
         var _loc3_:Object = getSkillNode(param1,param2);
         return int(ObjectAccessor.getFromObject(_loc3_,["attackAfter"]));
      }
      
      public static function isInSkillRange(param1:Monster, param2:AbstractLifeObject, param3:int, param4:int = -1) : Boolean
      {
         var _loc5_:Rectangle = computeSkillHitRect(param1,param3,param4);
         var _loc6_:Boolean = _loc5_.intersects(param2.outerBodyRect);
         Util.CE_Mark();
         return _loc6_;
      }
      
      public static function getMobNode(param1:int, param2:Array) : Object
      {
         return ObjectAccessor.getFromObject(PicTool.getMonsterObject(param1),param2);
      }
      
      public static function getSkillNode(param1:int, param2:int) : Object
      {
         var _loc3_:Object = getMobSkills(param1);
         return _loc3_ != null ? _loc3_[param2] : null;
      }
      
      public static function computeSkillHitRect(param1:Monster, param2:int, param3:int = -1) : Rectangle
      {
         var _loc4_:Rectangle = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:int = 0;
         if(param3 == -1)
         {
            _loc5_ = getMobSkillNode(param1.mobId,param2);
         }
         else
         {
            _loc6_ = getMobSkills(param1.mobId);
            if(_loc6_ != null)
            {
               _loc5_ = _loc6_[param3];
            }
         }
         if(_loc5_)
         {
            _loc7_ = _loc5_["hitRect"];
         }
         if(_loc7_)
         {
            _loc8_ = _loc7_["lt"];
            _loc9_ = _loc7_["rb"];
            _loc4_ = new Rectangle();
            _loc4_.left = _loc8_.x;
            _loc4_.top = _loc8_.y;
            _loc4_.right = _loc9_.x;
            _loc4_.bottom = _loc9_.y;
         }
         else
         {
            _loc4_ = SkillDataTool.getSkillHitRect(param2);
         }
         if(Job0.isProbSkill(param2))
         {
            _loc4_ = new Rectangle(-100,-80,100,80);
         }
         if(param1.direction == Direction.RIGHT)
         {
            _loc10_ = _loc4_.right;
            _loc4_.right = -_loc4_.left;
            _loc4_.left = -_loc10_;
         }
         _loc4_.offset(param1.x,param1.y);
         return _loc4_;
      }
      
      public static function getSkillHitEffect(param1:int, param2:int, param3:int) : Object
      {
         var _loc4_:Object = null;
         var _loc5_:Object = SkillDataTool.getSkillData(param1);
         return ObjectAccessor.getFromObject(_loc5_,["hit","0"]);
      }
      
      public static function getMobSkillNode(param1:int, param2:int) : Object
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc3_:Object = getMobSkills(param1);
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = int(_loc4_["skill"]);
            if(_loc5_ == param2)
            {
               return _loc4_;
            }
         }
         return null;
      }
      
      public static function drawTestRect(param1:Monster, param2:int, param3:int = -1) : void
      {
         var _loc4_:Rectangle = null;
         var _loc5_:Graphics = null;
         if(Config.DEBUG_MOB_SKILL)
         {
            _loc4_ = computeSkillHitRect(param1,param2,param3);
            _loc5_ = API.map.effectsLayer.graphics;
            _loc5_.clear();
            _loc5_.beginFill(16711680,0.5);
            _loc5_.drawRect(_loc4_.x,_loc4_.y,_loc4_.width,_loc4_.height);
         }
      }
      
      public static function getSkillCD(param1:int, param2:int) : int
      {
         var _loc3_:Object = getSkillNode(param1,param2);
         return _loc3_ != null ? int(_loc3_["time"]) : 0;
      }
      
      public static function getMobSkills(param1:int) : Object
      {
         return getMobNode(param1,["info","skill"]);
      }
      
      public static function isQuake(param1:int, param2:int) : Boolean
      {
         var _loc3_:Object = getSkillNode(param1,param2);
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["quake"]);
         return _loc4_ == 1;
      }
   }
}

