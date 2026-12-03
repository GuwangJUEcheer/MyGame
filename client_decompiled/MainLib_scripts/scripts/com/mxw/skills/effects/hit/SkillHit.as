package com.mxw.skills.effects.hit
{
   import com.mxw.common.gameCommon.TickMovie;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.display.ITick;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   
   public class SkillHit extends MovieClip
   {
      
      protected var content:ITick;
      
      public function SkillHit(param1:ITick)
      {
         super();
         this.content = param1;
         addChild(this.content as DisplayObject);
      }
      
      public function get frameQueueAniContent() : FrameQueueAnimation
      {
         return this.content as FrameQueueAnimation;
      }
      
      public function tick(param1:int) : void
      {
         if(this.content)
         {
            this.content.tick(param1);
            if(this.content is FrameQueueAnimation)
            {
               if(this.frameQueueAniContent.actionEnd())
               {
                  this.frameQueueAniContent.stop();
                  SkillHitHandler.getInstance().remove(this);
               }
            }
            else if(this.content is TickMovie)
            {
               if(this.tickMovieContent.actionEnd())
               {
                  SkillHitHandler.getInstance().remove(this);
               }
            }
         }
      }
      
      public function get tickMovieContent() : TickMovie
      {
         return this.content as TickMovie;
      }
   }
}

