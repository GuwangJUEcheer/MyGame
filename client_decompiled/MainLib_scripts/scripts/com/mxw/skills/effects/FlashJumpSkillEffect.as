package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.data.PlayerAttackInfo;
   import flash.display.MovieClip;
   
   public class FlashJumpSkillEffect extends AbstractSkillEffect
   {
      
      public function FlashJumpSkillEffect(param1:PlayerAttackInfo)
      {
         super();
         this.attackInfo = param1;
         _movie = new MovieClip();
      }
      
      override public function tick(param1:int) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         character = API.player;
         if(attackInfo.charId == character.objectId)
         {
            _loc4_ = attackInfo.direction;
            _loc5_ = _loc4_ == Direction.RIGHT ? 500 : -500;
            _loc6_ = -550;
            character.setVelocity({
               "x":_loc5_,
               "y":_loc6_
            });
         }
         var _loc2_:EffectInfo = new EffectInfo("Effect_flying",attackInfo.skillPos_x,attackInfo.skillPos_y,null,null,false);
         var _loc3_:Effect = new Effect(_loc2_);
         API.world.effectHandler.add(_loc3_);
         API.soundPlayer.play(SoundConstants.SOUND_COMMONSKILL_FLASH);
         EffectHandler.getInstance().remove(this);
      }
   }
}

