package
{
   import flash.display.BlendMode;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.filters.BlurFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   
   public dynamic class ZBLingHuaBreathGlowF extends MovieClip
   {
      
      private var _frame:Shape;
      
      private var _tick:Number = 0;
      
      private var _mythMode:Boolean;
      
      private var _baseFlow:MovieClip;
      
      private var _baseFlowProgress:Number = 0;
      
      private var _pulse:Shape;
      
      private var _innerHeat:Shape;
      
      private var _sweepMask:Shape;
      
      private var _sweepContainer:Sprite;
      
      private var _sweep:Shape;
      
      private var _sparkles:Array;
      
      public function ZBLingHuaBreathGlowF(param1:Boolean = false)
      {
         super();
         this._mythMode = param1;
         mouseEnabled = mouseChildren = false;
         blendMode = BlendMode.ADD;
         if(this._mythMode)
         {
            this.createMythChildren();
         }
         else
         {
            this._frame = new Shape();
            addChild(this._frame);
            this.drawFrame();
         }
         addEventListener(Event.ENTER_FRAME,this.onEnterFrame,false,0,true);
      }
      
      private function drawFrame() : void
      {
         this._frame.graphics.clear();
         this._frame.graphics.lineStyle(2,16768188,0.95);
         this._frame.graphics.drawRoundRect(1,1,36,36,8,8);
         this._frame.graphics.lineStyle(1,16763357,0.9);
         this._frame.graphics.drawRoundRect(4,4,30,30,6,6);
      }
      
      private function onEnterFrame(param1:Event) : void
      {
         var _loc2_:Number = 0;
         var _loc3_:int = 0;
         var _loc4_:Sprite = null;
         this._tick += 0.14;
         if(this._mythMode)
         {
            this._baseFlowProgress += 0.6;
            while(this._baseFlowProgress >= 1)
            {
               this._baseFlowProgress -= 1;
               this._baseFlow.nextFrame();
            }
            this._pulse.alpha = 0.16 + Math.sin(this._tick * 1.5) * 0.08;
            this._pulse.scaleX = this._pulse.scaleY = 0.94 + (Math.sin(this._tick * 1.5) + 1) * 0.06;
            this._innerHeat.alpha = 0.12 + Math.cos(this._tick * 1.2) * 0.06;
            this._innerHeat.scaleX = 0.9 + (Math.sin(this._tick * 1.1) + 1) * 0.05;
            this._innerHeat.scaleY = 0.88 + (Math.cos(this._tick * 1.25) + 1) * 0.06;
            this._sweep.x += 0.936;
            if(this._sweep.x > 42)
            {
               this._sweep.x = -8;
            }
            this._sweep.alpha = 0.52 + Math.sin(this._tick * 2.1) * 0.12;
            _loc3_ = 0;
            while(_loc3_ < this._sparkles.length)
            {
               _loc4_ = this._sparkles[_loc3_] as Sprite;
               _loc4_.alpha *= 0.91;
               _loc4_.scaleX = _loc4_.scaleY = Math.max(0.7,_loc4_.scaleX * 0.985);
               if(_loc4_.alpha < 0.08 && Math.random() > 0.84)
               {
                  this.resetSparkle(_loc4_);
               }
               _loc3_++;
            }
            filters = [new GlowFilter(16761259,0.8,10,10,2,1),new GlowFilter(16745472,0.45,20,20,1.4,1),new BlurFilter(1.5,1.5)];
            return;
         }
         _loc2_ = (Math.sin(this._tick) + 1) * 0.5;
         this.alpha = 0.42 + _loc2_ * 0.42;
         this.scaleX = this.scaleY = 0.98 + _loc2_ * 0.04;
         filters = [new GlowFilter(16768188,0.45 + _loc2_ * 0.45,6 + _loc2_ * 8,6 + _loc2_ * 8,1 + _loc2_ * 2,1,false,false),new GlowFilter(16763357,0.35 + _loc2_ * 0.3,14 + _loc2_ * 8,14 + _loc2_ * 8,1 + _loc2_ * 2,1,false,false)];
      }
      
      private function createMythChildren() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:int = 0;
         this._baseFlow = new EquipAnimationF();
         this._baseFlow.mouseChildren = this._baseFlow.mouseEnabled = false;
         this._baseFlow.stop();
         addChild(this._baseFlow);
         this._pulse = this.createPulse();
         addChild(this._pulse);
         this._innerHeat = this.createInnerHeat();
         addChild(this._innerHeat);
         this._sweepMask = new Shape();
         this._sweepMask.graphics.beginFill(16777215,1);
         this._sweepMask.graphics.drawRoundRect(2,2,34,34,8,8);
         this._sweepMask.graphics.endFill();
         addChild(this._sweepMask);
         this._sweepContainer = new Sprite();
         addChild(this._sweepContainer);
         this._sweep = this.createSweep();
         this._sweep.x = -8;
         this._sweep.y = 19;
         this._sweepContainer.addChild(this._sweep);
         this._sweepContainer.mask = this._sweepMask;
         this._sparkles = [];
         _loc2_ = 0;
         while(_loc2_ < 6)
         {
            _loc1_ = this.createSparkle();
            this._sparkles.push(_loc1_);
            addChild(_loc1_);
            this.resetSparkle(_loc1_,true);
            _loc2_++;
         }
      }
      
      private function createPulse() : Shape
      {
         var _loc1_:Shape = new Shape();
         var _loc2_:Matrix = new Matrix();
         _loc2_.createGradientBox(24,24,0,6,6);
         _loc1_.graphics.beginGradientFill(GradientType.RADIAL,[16777177,16762172,16744960],[0.38,0.16,0],[0,135,255],_loc2_);
         _loc1_.graphics.drawCircle(18,18,11);
         _loc1_.graphics.endFill();
         _loc1_.blendMode = BlendMode.SCREEN;
         return _loc1_;
      }
      
      private function createSweep() : Shape
      {
         var _loc1_:Shape = new Shape();
         var _loc2_:Matrix = new Matrix();
         _loc2_.createGradientBox(8,42,0,-4,-21);
         _loc1_.graphics.beginGradientFill(GradientType.LINEAR,[16777215,16773081,16751923,16744448],[0,0.88,0.5,0],[0,95,170,255],_loc2_);
         _loc1_.graphics.drawRect(-4,-21,8,42);
         _loc1_.graphics.endFill();
         _loc1_.rotation = -39;
         _loc1_.blendMode = BlendMode.SCREEN;
         return _loc1_;
      }
      
      private function createInnerHeat() : Shape
      {
         var _loc1_:Shape = new Shape();
         var _loc2_:Matrix = new Matrix();
         _loc2_.createGradientBox(20,20,0,8,8);
         _loc1_.graphics.beginGradientFill(GradientType.RADIAL,[16774128,16754454,16744448],[0.18,0.08,0],[0,150,255],_loc2_);
         _loc1_.graphics.drawRoundRect(9,9,18,18,8,8);
         _loc1_.graphics.endFill();
         return _loc1_;
      }
      
      private function createSparkle() : Sprite
      {
         var _loc1_:Sprite = new Sprite();
         _loc1_.graphics.beginFill(16777215,1);
         _loc1_.graphics.drawRect(-0.5,-3,1,6);
         _loc1_.graphics.drawRect(-3,-0.5,6,1);
         _loc1_.graphics.endFill();
         _loc1_.blendMode = BlendMode.SCREEN;
         return _loc1_;
      }
      
      private function resetSparkle(param1:Sprite, param2:Boolean = false) : void
      {
         var _loc3_:int = int(Math.random() * 4);
         var _loc4_:Number = 3 + Math.random() * 30;
         var _loc5_:Number = 3 + Math.random() * 30;
         if(_loc3_ == 0)
         {
            param1.x = _loc4_;
            param1.y = 1 + Math.random() * 3;
         }
         else if(_loc3_ == 1)
         {
            param1.x = _loc4_;
            param1.y = 35 + Math.random() * 2;
         }
         else if(_loc3_ == 2)
         {
            param1.x = 1 + Math.random() * 3;
            param1.y = _loc5_;
         }
         else
         {
            param1.x = 35 + Math.random() * 2;
            param1.y = _loc5_;
         }
         param1.alpha = param2 ? 0.15 + Math.random() * 0.18 : 0.45 + Math.random() * 0.45;
         param1.scaleX = param1.scaleY = 0.75 + Math.random() * 0.7;
         param1.rotation = Math.random() * 180;
         param1.filters = [new GlowFilter(16765184,0.9,4,4,1.5,1)];
      }
      
      public function dispose() : void
      {
         removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
      }
   }
}

