package com.mxw.game.world.handlers
{
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.flag.MapFlagInfo;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.map.Map;
   import com.mxw.map.data.Foothold;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Flag;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.effects.hit.SkillHit;
   import com.mxw.skills.effects.hit.SkillHitHandler;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   
   public class FlagHandler extends AbstractHandler
   {
      
      public var timeToFlagFighting:Number = 0;
      
      protected var _flags:Dictionary = new Dictionary();
      
      public function FlagHandler()
      {
         super();
      }
      
      public static function getInstance() : FlagHandler
      {
         return InstanceManager.createSingletonInstance(FlagHandler);
      }
      
      public function getFlag(param1:int) : Flag
      {
         return this._flags[param1];
      }
      
      public function applyDamage(param1:FlagDamageInfo) : void
      {
         var flag:Flag = null;
         var skill:int = 0;
         var skillHit:SkillHit = null;
         var hitData:FrameQueueAnimation = null;
         var damageInfo:FlagDamageInfo = param1;
         var createHit:Function = function(param1:int):ITick
         {
            var _loc2_:Object = null;
            _loc2_ = SkillDataTool.getHitObject(param1);
            if(!_loc2_)
            {
               return null;
            }
            var _loc3_:FrameQueueAnimation = new FrameQueueAnimation(true);
            _loc3_.data = _loc2_;
            return _loc3_;
         };
         flag = this._flags[damageInfo.flagOid];
         skill = damageInfo.skillId;
         if(flag != null)
         {
            hitData = createHit(skill) as FrameQueueAnimation;
            if(hitData == null)
            {
               return;
            }
            skillHit = new SkillHit(hitData);
            skillHit.x = flag.x;
            skillHit.y = flag.y + SkillDataTool.getHitPosYOffset(skill);
            SkillHitHandler.getInstance().add(skillHit);
         }
      }
      
      public function showHp(param1:int, param2:int, param3:int) : void
      {
         var _loc6_:int = 0;
         var _loc7_:Number = NaN;
         if(param1 != Map.getInstance().data.id)
         {
            return;
         }
         var _loc4_:Flag = this._flags[param2];
         if(_loc4_)
         {
            _loc6_ = _loc4_.info.flag_hp - param3;
            if(_loc6_ > 0)
            {
               _loc4_.player_addAttriChangeTip("",_loc6_,false,CocoStatType.MOB_HP_COMMON);
            }
            else if(_loc6_ < 0)
            {
               _loc4_.player_addAttriChangeTip("",-_loc6_,true,CocoStatType.MOB_HP_COMMON);
            }
            _loc4_.info.flag_hp = param3;
            _loc7_ = param3 * 1 / _loc4_.info.flag_maxhp;
            _loc4_.showHp(_loc7_);
         }
         var _loc5_:AbstractLifeObject = TargetHandler.getInstance().viewTarget;
         if(_loc5_ != null && _loc5_ is Flag && _loc5_.objectId == param2)
         {
            UI.getInstance().setTargetWindowMaxHp(param3,_loc4_.info.flag_maxhp);
         }
      }
      
      public function get flags() : Dictionary
      {
         return this._flags;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Flag = null;
         var _loc3_:* = undefined;
         for(_loc3_ in this._flags)
         {
            _loc2_ = this._flags[_loc3_];
            _loc2_.tick(param1);
         }
         if(this.timeToFlagFighting > 0)
         {
            this.timeToFlagFighting -= param1 / 1000;
         }
         else
         {
            this.timeToFlagFighting = 0;
         }
      }
      
      public function addFlag(param1:int, param2:MapFlagInfo) : void
      {
         if(this._flags[param1])
         {
            return;
         }
         if(param2.map_id != Map.getInstance().data.id)
         {
            return;
         }
         var _loc3_:Flag = new Flag(param2);
         _loc3_.objectId = param1;
         _loc3_.x = param2.x;
         _loc3_.y = param2.y;
         var _loc4_:Foothold = Map.getInstance().data.helper.getFootholdBelow(new Point(_loc3_.x,_loc3_.y - 30));
         if(_loc4_ != null)
         {
            _loc3_.currFoothold = _loc4_;
         }
         else
         {
            _loc3_.currFootholdId = 1;
         }
         this._flags[param1] = _loc3_;
      }
      
      public function removeFlag(param1:int) : void
      {
         var _loc3_:TargetHandler = null;
         var _loc2_:Flag = this._flags[param1];
         if(_loc2_ != null)
         {
            _loc3_ = TargetHandler.getInstance();
            if(_loc3_.curTarget == _loc2_)
            {
               _loc3_.curTarget = null;
            }
            if(_loc3_.viewTarget == _loc2_)
            {
               _loc3_.viewTarget = null;
            }
            if(_loc3_.petTarget == _loc2_)
            {
               _loc3_.petTarget = null;
            }
            if(_loc3_.mouseOverTarget == _loc2_)
            {
               _loc3_.mouseOverTarget = null;
            }
            ALayerManager.getInstance().removeChild(_loc2_);
            if(_loc2_ == World.getInstance().globalOverTarget)
            {
               _loc2_.handleOutMe();
            }
            delete this._flags[param1];
            _loc2_ = null;
         }
      }
      
      public function getCrtFlag() : Flag
      {
         var _loc1_:Flag = null;
         for each(_loc1_ in this._flags)
         {
            if(_loc1_.info.map_id == Map.getInstance().data.id)
            {
               return _loc1_;
            }
         }
         return null;
      }
      
      public function removeAll() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:Flag = null;
         for(_loc1_ in this._flags)
         {
            _loc2_ = this._flags[_loc1_];
            if(_loc2_)
            {
               this.removeFlag(_loc1_);
            }
         }
      }
   }
}

