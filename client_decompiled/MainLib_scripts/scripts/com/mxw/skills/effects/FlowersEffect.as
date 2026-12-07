package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   
   public class FlowersEffect implements IEffect
   {
      
      private var anim2:FrameQueueAnimation;
      
      protected var _numTick:int = 3;
      
      protected var width:int;
      
      protected var _petals:Array = [];
      
      private var anim:FrameQueueAnimation;
      
      protected var offset:Point;
      
      protected var _petalMap:Dictionary = new Dictionary();
      
      protected var _tickInterval:int = 0;
      
      protected var height:int;
      
      protected var _movie:MovieClip;
      
      protected var _duration:int;
      
      protected var _basePetals:Array;
      
      protected var _timePassed:int = 0;
      
      public function FlowersEffect(param1:int = 5000)
      {
         super();
         this._duration = param1;
         this._movie = new MovieClip();
         var _loc2_:Object = ImgUtil.getImg(ImgType.Skill,"Effect");
         var _loc3_:* = ObjectAccessor.getFromObject(_loc2_,"jiban.effect2");
         this.anim = new FrameQueueAnimation();
         this.anim.data = _loc3_;
         this._movie.addChild(this.anim);
         _loc3_ = ObjectAccessor.getFromObject(_loc2_,"jiban.effect1");
         this.anim2 = new FrameQueueAnimation();
         this.anim2.data = _loc3_;
      }
      
      protected function getOnePetal() : ByteArrayImage
      {
         var _loc1_:int = MathAD.rnd(0,3);
         var _loc2_:ByteArrayImage = this._basePetals[_loc1_];
         return _loc2_.clone();
      }
      
      public function tick(param1:int) : void
      {
         this._timePassed += param1;
         var _loc2_:* = API.world.camera;
         this.offset = new Point(_loc2_.x,_loc2_.y);
         this.width = Config.STAGE_WIDTH;
         this.height = Config.STAGE_HEIGHT;
         if(this._movie.contains(this.anim2))
         {
            this.anim2.tick(param1);
            this.anim2.x = this.offset.x + Config.STAGE_WIDTH * 0.5;
            this.anim2.y = this.offset.y + Config.STAGE_HEIGHT * 0.5;
            if(this.anim2.actionEnd())
            {
               this._movie.removeChild(this.anim2);
            }
         }
         if(this.anim.frame < this.anim.totalFrames - 1)
         {
            this.anim.x = this.offset.x + Config.STAGE_WIDTH * 0.5;
            this.anim.y = this.offset.y + Config.STAGE_HEIGHT * 0.5;
            this.anim.tick(param1);
            if(this.anim.frame < 10)
            {
               this.anim.alpha = this.anim.frame * 0.1 + 0.1;
            }
            if(this.anim.frame == this.anim.totalFrames - 4)
            {
               this._movie.addChild(this.anim2);
            }
         }
         else
         {
            this.anim.alpha -= 0.03;
            if(this.anim.alpha < 0)
            {
               EffectHandler.getInstance().remove(this);
            }
         }
      }
      
      protected function createRandomPetals(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:DisplayObject = null;
         var _loc2_:int = 0;
         while(_loc2_ < param1)
         {
            _loc3_ = MathAD.rnd(this.offset.x,this.offset.x + this.width);
            _loc4_ = this.offset.y;
            _loc5_ = this.getOnePetal();
            _loc5_.scaleX = _loc5_.scaleY = MathAD.rnd(5,10) / 10;
            _loc5_.alpha = MathAD.rnd(1,10) / 10;
            _loc5_.x = _loc3_;
            _loc5_.y = _loc4_;
            this._movie.addChild(_loc5_);
            this._petals.push(_loc5_);
            this._petalMap[_loc5_] = {"speed":MathAD.rnd(3,5)};
            _loc2_++;
         }
      }
      
      protected function tickPetals() : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:Number = NaN;
         if(this._petals.length < 1)
         {
            return;
         }
         var _loc1_:* = int(this._petals.length - 1);
         while(_loc1_ > -1)
         {
            _loc2_ = this._petals[_loc1_];
            _loc3_ = Number(this._petalMap[_loc2_].speed);
            _loc2_.rotation += 1;
            _loc2_.y += _loc3_;
            _loc2_.x += Math.sin(_loc2_.y / 30) * _loc3_;
            if(_loc2_.y > this.offset.y + this.height)
            {
               this._movie.removeChild(_loc2_);
               this._petals.splice(_loc1_,1);
               delete this._petalMap[_loc2_];
            }
            _loc1_--;
         }
      }
      
      public function get movieDO() : DisplayObjectContainer
      {
         return this._movie;
      }
   }
}

