package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.map.Map;
   import com.mxw.map.data.MapDataHelper;
   import com.mxw.roles.Character;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import flash.display.MovieClip;
   
   public class FlashMoveEffect extends AbstractSkillEffect
   {
      
      public function FlashMoveEffect(param1:PlayerAttackInfo)
      {
         var _loc2_:int = 0;
         var _loc3_:MapDataHelper = null;
         var _loc4_:Character = null;
         var _loc5_:Object = null;
         super();
         this.attackInfo = param1;
         _movie = new MovieClip();
         if(API.player.objectId == param1.charId)
         {
            _loc2_ = SkillDataTool.getSkillValue(param1.skillId,param1.skillLevel);
            _loc2_ = 400;
            _loc3_ = Map.getInstance().data.helper;
            _loc4_ = API.player;
            _loc5_ = _loc3_.getRushPositionInfo(_loc4_.getPosition(),_loc4_.currFoothold,_loc4_.direction,_loc2_);
            if((Boolean(_loc5_)) && Boolean(_loc5_["foothold"]) && Boolean(_loc5_["position"]))
            {
               _loc4_.setFoothold(_loc5_["foothold"],_loc5_["position"]);
               _loc4_.cameraTurnThisTick = true;
            }
            API.soundPlayer.play(SoundConstants.SOUND_COMMONSKILL_FLASH);
         }
      }
      
      override public function tick(param1:int) : void
      {
         EffectHandler.getInstance().remove(this);
      }
   }
}

