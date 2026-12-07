package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.data.skills.Job100;
   import com.mxw.common.data.skills.Job200;
   import com.mxw.common.data.skills.Job300;
   import com.mxw.common.data.skills.Job400;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.Monster;
   import com.mxw.roles.controllers.KeyController;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.skills.AbstractAttackSkill;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   import flash.net.URLRequest;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class AbstractCloseAttackEffect extends AbstractSkillEffect
   {
      
      private static const SHADOW_CLONE_AUDIO_NEAR:Number = 180;
      
      private static const SHADOW_CLONE_AUDIO_FAR:Number = 1400;
      
      private static const SHADOW_CLONE_AUDIO_PAN_DISTANCE:Number = 900;
      
      private static var shadowCloneSounds:Array = [];
      
      protected var isApplayDamage:Boolean = false;
      
      protected var target:AbstractLifeObject;
      
      protected var isApplied:Boolean = false;
      
      protected var isFollow:Boolean = false;
      
      protected var valid:Boolean = true;
      
      protected var pastTime:int;
      
      private var castControlReason:String;
      
      public function AbstractCloseAttackEffect(param1:PlayerAttackInfo)
      {
         var _loc2_:Rectangle = null;
         var _loc3_:Boolean = false;
         var _loc4_:String = null;
         var _loc5_:Boolean = false;
         super();
         _movie = new MovieClip();
         this.attackInfo = param1;
         this.skillId = param1.skillId;
         this.skillLevel = param1.skillLevel;
         _loc4_ = param1.tag != null && typeof param1.tag == "object" && param1.tag.semantic != null ? String(param1.tag.semantic).toLowerCase() : "";
         this.character = API.characterHandler.getCharacter(param1.charId);
         if(!character)
         {
            if(!(_loc4_ == "shadow_clone_summon" || _loc4_ == "shadow_clone_despawn"))
            {
               this.valid = false;
               return;
            }
            this.character = API.player;
         }
         if(_loc4_ == "flying_raijin_state")
         {
            updateFlyingRaijinBuff(param1);
            this.valid = false;
            return;
         }
         if(_loc4_ == "shadow_clone_state")
         {
            updateShadowCloneBuff(param1);
            this.valid = false;
            return;
         }
         _loc5_ = _loc4_ == "flying_raijin_phase";
         _loc3_ = _loc4_ == "shadow_clone_summon" || _loc4_ == "shadow_clone_despawn";
         if(_loc3_)
         {
            playShadowCloneSpatialSound(_loc4_,param1.skillPos_x,param1.skillPos_y);
            this.skillId = Job0.SpecialSkill2;
         }
         if((this.skillId == Job0.SpecialSkill2 || this.skillId == Job0.SpecialSkill3) && !_loc3_)
         {
            this.valid = false;
            return;
         }
         if((this.skillId == Job0.SpecialSkill4 || this.skillId == Job0.SpecialSkill5) && !_loc5_)
         {
            this.valid = false;
            return;
         }
         this.direction = character.direction;
         this.effectPos = _loc3_ || _loc5_ ? new Point(param1.skillPos_x,param1.skillPos_y) : new Point(character.x,character.y);
         if(param1.players.length > 0)
         {
            if(param1.players.indexOf(API.player.objectId) != -1)
            {
               this.target = API.player;
               _loc2_ = SkillDataTool.getSkillHitRect(skillId);
               if(_loc2_.width > 0 && GeomUtil.getDistance(this.target.x,this.target.y,character.x,character.y) > _loc2_.width * 1.5)
               {
                  this.valid = false;
                  return;
               }
            }
            else
            {
               this.target = API.characterHandler.getCharacter(param1.players[0]);
            }
         }
         else if(param1.tag)
         {
            this.target = API.flagHandler.getFlag(param1.tag);
         }
         else if(param1.mobs.length > 0)
         {
            this.target = API.monsterHandler.monsters[param1.mobs[0]];
         }
         if(this.skillId == Job0.feint6)
         {
            if(param1.direction == Direction.LEFT || param1.direction == Direction.RIGHT)
            {
               this.direction = param1.direction;
            }
            else if(Boolean(this.target) && Boolean(this.target.outerBodyRect) && Boolean(this.character.outerBodyRect))
            {
               this.direction = GeomUtil.getRectangleDirection(this.character.outerBodyRect,this.target.outerBodyRect);
            }
            this.character.direction = this.direction;
         }
         if(this.skillId == Job0.feint10 && this.character == API.player && this.target == null)
         {
            this.valid = false;
            return;
         }
         effect = createEffect();
         if(effect)
         {
            effect.x = this.effectPos.x;
            effect.y = this.effectPos.y;
            effect.scaleX = direction == Direction.LEFT ? 1 : -1;
            if(SkillDataTool.getReverseEffectDirection(skillId) != 0)
            {
               effect.scaleX *= -1;
            }
            if(!isHideEffect)
            {
               _movie.addChild(effect);
            }
            eNumChildren += 1;
         }
         this.lockShenluoCastControl();
      }
      
      private static function updateFlyingRaijinBuff(param1:PlayerAttackInfo) : void
      {
         var skillId:int = param1.skillId;
         var active:Boolean = param1.tag != null && Boolean(param1.tag.active);
         var durationMs:int = param1.tag != null ? int(param1.tag.duration_ms) : 0;
         var skillName:String = null;
         var description:String = null;
         var data:Object = null;
         if(API.ui == null || API.ui.content == null || API.ui.content.buffPanel == null)
         {
            return;
         }
         API.ui.content.buffPanel.removeBuff(skillId);
         if(!active || durationMs <= 0)
         {
            return;
         }
         skillName = StringTool.getSkillString(skillId);
         description = skillId == Job0.SpecialSkill4 ? "第二段可连用时间" : "飞雷神标记剩余时间";
         data = {
            "skillId":skillId,
            "name":(skillId == Job0.SpecialSkill4 ? skillName + " · 第二段" : skillName),
            "remainTime":durationMs / 1000,
            "totalTime":durationMs / 1000,
            "desc":description,
            "icon":PicTool.getSkillPic(skillId)
         };
         API.ui.content.buffPanel.autoRemove = true;
         API.ui.content.buffPanel.addBuff(data);
      }
      
      private static function updateShadowCloneBuff(param1:PlayerAttackInfo) : void
      {
         var skillId:int = param1.skillId;
         var active:Boolean = param1.tag != null && Boolean(param1.tag.active);
         var durationMs:int = param1.tag != null ? int(param1.tag.duration_ms) : 0;
         var skillName:String = null;
         var data:Object = null;
         if(API.ui == null || API.ui.content == null || API.ui.content.buffPanel == null)
         {
            return;
         }
         API.ui.content.buffPanel.removeBuff(skillId);
         if(!active || durationMs <= 0)
         {
            return;
         }
         skillName = StringTool.getSkillString(skillId);
         data = {
            "skillId":skillId,
            "name":skillName,
            "remainTime":durationMs / 1000,
            "totalTime":durationMs / 1000,
            "desc":"分身剩余时间",
            "icon":PicTool.getSkillPic(skillId)
         };
         API.ui.content.buffPanel.autoRemove = true;
         API.ui.content.buffPanel.addBuff(data);
      }
      
      private static function playShadowCloneSpatialSound(param1:String, param2:Number, param3:Number) : void
      {
         var dx:Number = Number(NaN);
         var dy:Number = Number(NaN);
         var distance:Number = Number(NaN);
         var attenuation:Number = Number(NaN);
         var volume:Number = Number(NaN);
         var pan:Number = Number(NaN);
         var sound:Sound = null;
         var channel:SoundChannel = null;
         var record:Object = null;
         if(API.player == null || SysCfg.getInstance().sfxVolume <= 0)
         {
            return;
         }
         dx = param2 - API.player.x;
         dy = param3 - API.player.y;
         distance = Math.sqrt(dx * dx + dy * dy);
         if(distance >= SHADOW_CLONE_AUDIO_FAR)
         {
            return;
         }
         attenuation = distance <= SHADOW_CLONE_AUDIO_NEAR ? 1 : 1 - (distance - SHADOW_CLONE_AUDIO_NEAR) / (SHADOW_CLONE_AUDIO_FAR - SHADOW_CLONE_AUDIO_NEAR);
         volume = Math.max(0,Math.min(1,SysCfg.getInstance().sfxVolume * attenuation));
         pan = Math.max(-0.7,Math.min(0.7,dx / SHADOW_CLONE_AUDIO_PAN_DISTANCE));
         sound = new Sound();
         record = {
            "sound":sound,
            "channel":null
         };
         shadowCloneSounds.push(record);
         sound.addEventListener(IOErrorEvent.IO_ERROR,onShadowCloneSoundFinished,false,0,true);
         sound.load(new URLRequest(Config.BASE_URL + (param1 == "shadow_clone_summon" ? "audio/shadow-clone-summon.mp3" : "audio/shadow-clone-despawn.mp3")));
         channel = sound.play(0,0,new SoundTransform(volume,pan));
         record.channel = channel;
         if(channel != null)
         {
            channel.addEventListener(Event.SOUND_COMPLETE,onShadowCloneSoundFinished,false,0,true);
         }
      }
      
      private static function onShadowCloneSoundFinished(param1:Event) : void
      {
         var index:int = shadowCloneSounds.length - 1;
         var record:Object = null;
         while(index >= 0)
         {
            record = shadowCloneSounds[index];
            if(param1.currentTarget == record.sound || param1.currentTarget == record.channel)
            {
               if(record.channel != null)
               {
                  record.channel.removeEventListener(Event.SOUND_COMPLETE,onShadowCloneSoundFinished);
               }
               record.sound.removeEventListener(IOErrorEvent.IO_ERROR,onShadowCloneSoundFinished);
               shadowCloneSounds.splice(index,1);
               return;
            }
            index--;
         }
      }
      
      private function lockShenluoCastControl() : void
      {
         var controller:KeyController = null;
         if(this.skillId != Job0.feint10 || this.character != API.player)
         {
            return;
         }
         controller = this.character.controller as KeyController;
         if(controller == null)
         {
            return;
         }
         this.character.stopPathFind();
         this.castControlReason = "skill_4009_cast_" + getTimer() + "_" + Math.random();
         controller.setDirInControl(false,this.castControlReason);
         setTimeout(this.releaseShenluoCastControl,1200);
      }
      
      private function releaseShenluoCastControl() : void
      {
         var controller:KeyController = null;
         if(this.castControlReason == null || this.castControlReason == "")
         {
            return;
         }
         if(API.player != null)
         {
            controller = API.player.controller as KeyController;
         }
         if(controller != null)
         {
            controller.setDirInControl(true,this.castControlReason);
         }
         this.castControlReason = "";
      }
      
      protected function applyDamages() : void
      {
         var _loc1_:AttackInfo = null;
         var _loc2_:FlagDamageInfo = null;
         if(this.skillId == Job0.SpecialSkill2 || this.skillId == Job0.SpecialSkill3 || this.skillId == Job0.SpecialSkill4 || this.skillId == Job0.SpecialSkill5)
         {
            return;
         }
         if(!this.target)
         {
            return;
         }
         if(character == API.player)
         {
            if(Job0.isCloseAttackSkill(skillId))
            {
               AbstractAttackSkill.triggerLunhuiyan3();
            }
            if(this.target is Monster)
            {
               _loc1_ = AbstractAttackSkill.createDamageMsg(skillId,character.objectId,direction,effectPos,attackInfo.stance,[this.target]);
               if(skillId == Job100.Attack2 || skillId == Job200.Attack2 || skillId == Job300.Attack2 || skillId == Job400.Attack2)
               {
                  if(Job0.startTimer != 0)
                  {
                     ++Job0.attackCount;
                  }
               }
               AbstractAttackSkill.triggerSkill(skillId,skillLevel,effectPos,direction,this.target);
               API.client.requestMobAttack(_loc1_);
            }
            else if(this.target is Character)
            {
               AbstractAttackSkill.triggerSkill(skillId,skillLevel,effectPos,direction,this.target);
            }
            else if(this.target is Flag)
            {
               _loc2_ = AbstractAttackSkill.createDamageFlagMsg(skillId,this.target.objectId,direction,effectPos,attackInfo.stance,this.target);
               if(_loc2_ != null)
               {
                  API.client.requestDamageMapFlag(_loc2_);
               }
            }
         }
         else if(this.target.objectId == API.player.objectId)
         {
            AbstractAttackSkill.checkAndTakePlayerDamage(character.objectId,attackInfo.atk,attackInfo.avd,skillId,skillLevel,direction,this.target);
         }
      }
      
      protected function canApplayDamage() : Boolean
      {
         return this.pastTime > SkillDataTool.getHitAfter(skillId) || this.isApplayDamage;
      }
      
      protected function onEffectRemove() : void
      {
         this.releaseShenluoCastControl();
         this.isApplayDamage = true;
         EffectHandler.getInstance().remove(this);
      }
      
      override public function tick(param1:int) : void
      {
         if(!character || !this.valid)
         {
            this.releaseShenluoCastControl();
            EffectHandler.getInstance().remove(this);
            return;
         }
         if(eNumChildren < 1)
         {
            this.onEffectRemove();
         }
         this.pastTime += param1;
         if(effect != null)
         {
            effect.tick(param1);
            if(this.isFollow)
            {
               effect.x = character.x;
               effect.y = character.y;
            }
            if(effect.actionEnd())
            {
               if(_movie.contains(effect))
               {
                  _movie.removeChild(effect);
               }
               var _loc3_:int = int(eNumChildren - 1);
               eNumChildren = _loc3_;
               effect = null;
            }
         }
         if(this.canApplayDamage() && !this.isApplied)
         {
            this.isApplied = true;
            this.applyDamages();
         }
      }
   }
}

