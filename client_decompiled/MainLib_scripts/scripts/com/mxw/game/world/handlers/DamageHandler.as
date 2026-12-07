package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.data.DamagePlayerInfo;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.game.world.World;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.roles.mobAttack.MobAttackTool;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.effects.AbstractSkillEffect;
   import com.mxw.skills.effects.BeatBackEffect;
   import com.mxw.skills.effects.EffectHandler;
   import com.mxw.skills.effects.hit.SkillHit;
   import com.mxw.skills.effects.hit.SkillHitHandler;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.utils.getTimer;
   
   public class DamageHandler extends AbstractHandler
   {
      
      public function DamageHandler()
      {
         super();
      }
      
      public static function getInstance() : DamageHandler
      {
         return InstanceManager.createSingletonInstance(DamageHandler);
      }
      
      public function addDamage(param1:DamagePlayerInfo) : void
      {
         var _loc9_:Character = null;
         var _loc10_:SkillHit = null;
         var _loc11_:FrameQueueAnimation = null;
         var _loc12_:Boolean = false;
         var _loc13_:String = null;
         var _loc14_:PlayerAttackInfo = null;
         var _loc15_:* = undefined;
         var _loc2_:int = param1.cid;
         var _loc3_:int = param1.skill;
         var _loc4_:int = param1.damage;
         var _loc5_:int = param1.oid;
         var _loc6_:int = param1.direction;
         var _loc7_:int = param1.monsteridfrom;
         var _loc8_:Monster = MonsterHandler.getInstance().monsters[_loc5_];
         _loc9_ = CharacterHandler.getInstance().getCharacter(_loc2_);
         if(_loc9_ == null || !_loc8_)
         {
            return;
         }
         if(_loc2_ == API.dataCenter.spouseId)
         {
            TargetHandler.getInstance().addSpouseTarget(_loc5_,false);
            TraceUtil.debugTrace(_loc5_ + "攻击了配偶!");
         }
         if(_loc2_ == API.player.objectId)
         {
            _loc9_.lastAttacker = _loc8_;
            API.attackHandler.lastAttackTime = getTimer();
         }
         if(_loc4_ > 0)
         {
            _loc9_.isHit = true;
            _loc11_ = this.createMobHit(_loc3_,_loc8_.mobId,_loc7_);
            if(_loc11_)
            {
               _loc12_ = SkillDataTool.isSkillHitSymmetical(_loc3_);
               _loc10_ = new SkillHit(_loc11_);
               if(!_loc12_ && _loc8_.x < API.player.x)
               {
                  _loc10_.scaleX = -1;
               }
               _loc10_.x = _loc9_.x;
               _loc10_.y = _loc9_.y + SkillDataTool.getHitPosYOffset(_loc3_);
               SkillHitHandler.getInstance().add(_loc10_);
            }
            else
            {
               _loc10_ = new SkillHit(this.createMobHit(0,_loc8_.mobId,_loc7_));
               _loc10_.x = _loc9_.x;
               _loc10_.y = _loc9_.y + SkillDataTool.getHitPosYOffset(0);
               SkillHitHandler.getInstance().add(_loc10_);
            }
            if(_loc6_ == 1)
            {
               if(_loc9_ == API.player)
               {
                  _loc9_.player_addAttriChangeTip(LangUtilCore.get("FIGHT_ZHIMING"),_loc4_,false,CocoStatType.CHAR_HP_BSK);
               }
               else
               {
                  _loc9_.player_addAttriChangeTip(LangUtilCore.get("FIGHT_BSK"),_loc4_,false,CocoStatType.CHAR_HP_BSK);
               }
            }
            else
            {
               _loc9_.player_addAttriChangeTip("",_loc4_,false,CocoStatType.CHAR_HP_COMMON);
            }
            if(!param1.skillTrigger)
            {
               _loc13_ = AbstractSkillEffect.getPlayerSkillFlowText(_loc3_,_loc2_);
               if(_loc13_)
               {
                  _loc9_.player_addAttriChangeTip(_loc13_,0,true,CocoStatType.SKILL);
               }
            }
            else if(_loc3_ == Job0.ProbAttack1)
            {
               _loc14_ = new PlayerAttackInfo();
               _loc14_.charId = -1;
               _loc14_.direction = GeomUtil.getRectangleDirection(_loc8_.outerBodyRect,_loc9_.outerBodyRect);
               _loc14_.mobs = [];
               _loc14_.players = [World.getInstance().player.objectId];
               _loc14_.skillId = _loc3_;
               _loc15_ = InstanceManager.createInstance(BeatBackEffect,[_loc14_]);
               if(_loc15_)
               {
                  EffectHandler.getInstance().add(_loc15_);
               }
            }
         }
         else
         {
            _loc9_.player_addAttriChangeTip("",_loc4_,false,CocoStatType.CHAR_HP_COMMON);
         }
      }
      
      private function createMobHit(param1:int, param2:int, param3:int) : FrameQueueAnimation
      {
         var _loc4_:Object = MobAttackTool.getSkillHitEffect(param1,param2,param3);
         if(!_loc4_)
         {
            return null;
         }
         var _loc5_:FrameQueueAnimation = new FrameQueueAnimation();
         _loc5_.data = _loc4_;
         return _loc5_;
      }
   }
}

