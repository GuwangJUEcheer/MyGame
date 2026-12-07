package com.mxw.skills.effects
{
   import com.mxw.data.PlayerAttackInfo;
   import flash.display.MovieClip;
   
   public class EmptySkillEffect extends AbstractSkillEffect
   {
      
      public function EmptySkillEffect(param1:PlayerAttackInfo)
      {
         super();
         _movie = new MovieClip();
      }
      
      override public function tick(param1:int) : void
      {
         EffectHandler.getInstance().remove(this);
         this.applyEffect();
      }
      
      protected function applyEffect() : void
      {
      }
   }
}

