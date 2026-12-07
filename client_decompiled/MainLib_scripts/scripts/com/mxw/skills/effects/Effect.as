package com.mxw.skills.effects
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.TickMovie;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import flash.display.DisplayObjectContainer;
   
   public class Effect implements IEffect
   {
      
      protected var _movie:TickMovie;
      
      protected var _frameQueue:FrameQueueAnimation;
      
      public var info:EffectInfo;
      
      public function Effect(param1:EffectInfo)
      {
         super();
         this.info = param1;
         this.create();
      }
      
      public function tick(param1:int) : void
      {
         if(this.info.hasClassDefine)
         {
            this._movie.tick(param1);
            if(this.info.target)
            {
               this._movie.x = this.info.target.x;
               this._movie.y = this.info.target.y;
            }
            if(this._movie.hasReachedAnimationEnd())
            {
               if(this.info.onEnd != null)
               {
                  this.info.onEnd();
               }
               this._movie.pause = true;
               EffectHandler.getInstance().remove(this);
            }
         }
         else
         {
            this._frameQueue.tick(param1);
            if(this.info.target)
            {
               this._frameQueue.x = this.info.target.x;
               this._frameQueue.y = this.info.target.y;
            }
            if(this._frameQueue.actionEnd())
            {
               if(this.info.onEnd != null)
               {
                  this.info.onEnd();
               }
               EffectHandler.getInstance().remove(this);
            }
         }
      }
      
      protected function create() : void
      {
         var _loc1_:Object = null;
         var _loc2_:String = null;
         if(this.info.hasClassDefine)
         {
            this._movie = new TickMovie();
            this._movie.motion = this.info.type;
            this._movie.fps = 100;
            this._movie.x = this.info.startX;
            this._movie.y = this.info.startY;
         }
         else
         {
            this._frameQueue = new FrameQueueAnimation();
            this._frameQueue.setLoopThisAction(false);
            _loc1_ = ImgUtil.getImg(ImgType.Etc,"effects");
            _loc2_ = this.info.type.split("_")[1];
            this._frameQueue.data = ObjectAccessor.getFromObject(_loc1_,_loc2_);
            this._frameQueue.x = this.info.startX;
            this._frameQueue.y = this.info.startY;
         }
      }
      
      public function get movieDO() : DisplayObjectContainer
      {
         return this.info.hasClassDefine ? this._movie : this._frameQueue;
      }
   }
}

