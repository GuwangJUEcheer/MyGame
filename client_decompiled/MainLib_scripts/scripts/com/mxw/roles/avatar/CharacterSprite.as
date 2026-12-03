package com.mxw.roles.avatar
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.Animation;
   import com.mxw.common.gameCommon.display.CharacterItem;
   import com.mxw.common.gameCommon.display.InteractivePNG;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.enums.Action;
   import flash.display.BitmapData;
   import flash.display.BlendMode;
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.filters.BlurFilter;
   import flash.filters.GlowFilter;
   import flash.geom.ColorTransform;
   import flash.geom.Matrix;
   
   public class CharacterSprite extends Animation implements ICharcterSprite
   {
      
      public static const BMP_X:Number = 150;
      
      public static const BMP_Y:Number = 250;
      
      private var _ring1:int = -1;
      
      private var _ring2:int = -1;
      
      private var _ring3:int = -1;
      
      private var _ring4:int = -1;
      
      private var _earrings:int = -1;
      
      private var _cap:int = -1;
      
      protected var _attackSpeed:int = 100;
      
      private var _isPlayer:Boolean;
      
      private var _waitAfterimageRes:Boolean = false;
      
      protected var charCfg:Object;
      
      public var skinObj:Object;
      
      private var _weapon:int = -1;
      
      private var _face:int = -1;
      
      private var _crtCharXRight:Number;
      
      private var _skin:int = -1;
      
      private var _crtCharXLeft:Number;
      
      private var ci:CharacterItem;
      
      private var _glove:int = -1;
      
      private var _skinLingQiObj:Object;
      
      private var _coat:int = -1;
      
      private var _showLingQi:Boolean = true;
      
      private var _lingQiFace:int = -1;
      
      private var _lingQiColor:int = 0;
      
      private var _attackRequested:Boolean = false;
      
      private var _nacklace:int = -1;
      
      private var _pants:int = -1;
      
      private var ciAfterImage:CharacterItem;
      
      private var ciAfterGlow:CharacterItem;
      
      private var lingQiSweepContainer:Sprite;
      
      private var lingQiSweepMask:CharacterItem;
      
      private var lingQiSweep:Shape;
      
      private var ciAfterTrailNear:CharacterItem;
      
      private var ciAfterTrailFar:CharacterItem;
      
      private var lingQiSparkleContainer:Sprite;
      
      private var lingQiSparkles:Array;
      
      private var lingQiAura:Shape;
      
      private var lingQiParticleContainer:Sprite;
      
      private var lingQiParticles:Array;
      
      private var lingQiEmberContainer:Sprite;
      
      private var lingQiEmbers:Array;
      
      private var lingQiMist:Shape;
      
      private var lingQiRipple:Shape;
      
      private var lingQiDualSweep:Shape;
      
      private var lingQiEffectTick:Number = 0;
      
      private var lingQiSweepMinX:Number = 0;
      
      private var lingQiSweepMaxX:Number = 0;
      
      private var lingQiEffectWidth:Number = 0;
      
      private var lingQiEffectHeight:Number = 0;
      
      private var _shoes:int = -1;
      
      private var _belt:int = -1;
      
      private var _crtCharHeight:Number;
      
      public function CharacterSprite(param1:Boolean = false)
      {
         this._isPlayer = param1;
         super();
         _direction = Direction.RIGHT;
         this.ci = new CharacterItem();
         addChild(this.ci);
      }
      
      override public function set frame(param1:int) : void
      {
         if(_frame != param1)
         {
            _invalid = true;
            _frame = param1;
            this._attackRequested = false;
         }
      }
      
      public function set ring3(param1:int) : void
      {
         this._ring3 = param1;
         _invalid = true;
      }
      
      public function set ring4(param1:int) : void
      {
         this._ring4 = param1;
         _invalid = true;
      }
      
      public function get ring1() : int
      {
         return this._ring1;
      }
      
      public function set ring1(param1:int) : void
      {
         this._ring1 = param1;
         _invalid = true;
      }
      
      public function get belt() : int
      {
         return this._belt;
      }
      
      public function set belt(param1:int) : void
      {
         this._belt = param1;
         _invalid = true;
      }
      
      public function get ring3() : int
      {
         return this._ring3;
      }
      
      public function set ring2(param1:int) : void
      {
         this._ring2 = param1;
         _invalid = true;
      }
      
      public function get charHeight() : Number
      {
         return this._crtCharHeight;
      }
      
      public function get attackRequested() : Boolean
      {
         return this._attackRequested;
      }
      
      public function get weapon() : int
      {
         return this._weapon;
      }
      
      public function getPortrait(param1:int) : Sprite
      {
         var _loc2_:CharacterSprite = this.clone();
         _loc2_.setAction(param1);
         _loc2_.frame = 0;
         _loc2_.render();
         return _loc2_;
      }
      
      override public function get totalFrames() : int
      {
         var _loc3_:String = null;
         var _loc1_:Object = ObjectAccessor.getFromObject(this.skinObj,Action.ActionName[_action]);
         var _loc2_:int = 0;
         if(_loc1_)
         {
            for(_loc3_ in _loc1_)
            {
               _loc2_++;
            }
         }
         return _loc2_;
      }
      
      public function get ring2() : int
      {
         return this._ring2;
      }
      
      public function get lingQiFace() : int
      {
         return this._lingQiFace;
      }
      
      public function get lingQiColor() : int
      {
         return this._lingQiColor;
      }
      
      override public function get allActions() : Array
      {
         var _loc2_:String = null;
         var _loc1_:Array = [];
         for(_loc2_ in this.skinObj)
         {
            _loc1_.push(_loc2_);
         }
         return _loc1_;
      }
      
      private function copyxy(param1:Object, param2:Object) : Object
      {
         if(Boolean(param1) && Boolean(param2))
         {
            param1.x = param2.x;
            param1.y = param2.y;
         }
         else if(!param1 && Boolean(param2))
         {
            param1 = {
               "x":param2.x,
               "y":param2.y
            };
         }
         else
         {
            param1 = {
               "x":0,
               "y":0
            };
         }
         return param1;
      }
      
      public function set weapon(param1:int) : void
      {
         this._weapon = param1;
         _invalid = true;
      }
      
      public function set attackRequested(param1:Boolean) : void
      {
         this._attackRequested = param1;
      }
      
      public function get ring4() : int
      {
         return this._ring4;
      }
      
      public function set coat(param1:int) : void
      {
         this._coat = param1;
         _invalid = true;
      }
      
      override public function play() : void
      {
         super.play();
      }
      
      override public function get interactiveSprite() : DisplayObject
      {
         return this.ci;
      }
      
      public function set showLingQi(param1:Boolean) : void
      {
         this._showLingQi = param1;
         this.updateLingQiEffectVisibility();
      }
      
      private function isLingQiPulseEffectEnabled() : Boolean
      {
         return UIConfig.lingQiEffectPulseEnabled;
      }
      
      private function isLingQiGlowEffectEnabled() : Boolean
      {
         return UIConfig.lingQiEffectGlowEnabled;
      }
      
      private function isLingQiSweepEffectEnabled() : Boolean
      {
         return UIConfig.lingQiEffectSweepEnabled;
      }
      
      private function isLingQiSparkleEffectEnabled() : Boolean
      {
         return UIConfig.lingQiEffectSparkleEnabled;
      }
      
      private function isLingQiTrailEffectEnabled() : Boolean
      {
         return false;
      }
      
      private function isLingQiAuraEffectEnabled() : Boolean
      {
         return false;
      }
      
      private function isLingQiParticlesEffectEnabled() : Boolean
      {
         return false;
      }
      
      private function isLingQiOutlineEffectEnabled() : Boolean
      {
         return false;
      }
      
      private function isLingQiEmberEffectEnabled() : Boolean
      {
         return false;
      }
      
      private function isLingQiMistEffectEnabled() : Boolean
      {
         return UIConfig.lingQiEffectMistEnabled;
      }
      
      private function isLingQiDualSweepEffectEnabled() : Boolean
      {
         return false;
      }
      
      private function isLingQiRippleEffectEnabled() : Boolean
      {
         return false;
      }
      
      private function hasAnyLingQiExtraEffectEnabled() : Boolean
      {
         return this.isLingQiPulseEffectEnabled() || this.isLingQiGlowEffectEnabled() || this.isLingQiSweepEffectEnabled() || this.isLingQiSparkleEffectEnabled() || this.isLingQiMistEffectEnabled();
      }
      
      override public function setAction(param1:int, param2:Boolean = true, param3:Boolean = false) : void
      {
         if(_action != param1)
         {
            _action = param1;
            _frame = 0;
            _pastTime = 0;
            _invalid = true;
            _actionEnd = false;
         }
         _toLoopThisAction = param2;
      }
      
      public function set lingQiFace(param1:int) : void
      {
         this._lingQiFace = param1;
         this._skinLingQiObj = ImgUtil.getImg(ImgType.M_Char,this._lingQiFace);
         this._waitAfterimageRes = false;
         _invalid = true;
      }
      
      public function set lingQiColor(param1:int) : void
      {
         this._lingQiColor = param1;
         if(this.ciAfterImage)
         {
            this.applyLingQiColor(this.ciAfterImage);
         }
         if(this.ciAfterGlow)
         {
            this.applyLingQiColor(this.ciAfterGlow);
         }
      }
      
      public function get glove() : int
      {
         return this._glove;
      }
      
      public function set earrings(param1:int) : void
      {
         this._earrings = param1;
         _invalid = true;
      }
      
      public function get face() : int
      {
         return this._face;
      }
      
      public function clone() : CharacterSprite
      {
         var _loc1_:CharacterSprite = new CharacterSprite();
         _loc1_.skin = this.skin;
         _loc1_.face = this.face;
         _loc1_.cap = this.cap;
         _loc1_.nacklace = this.nacklace;
         _loc1_.earrings = this.earrings;
         _loc1_.coat = this.coat;
         _loc1_.pants = this.pants;
         _loc1_.shoes = this.shoes;
         _loc1_.glove = this.glove;
         _loc1_.ring1 = this.ring1;
         _loc1_.ring2 = this.ring2;
         _loc1_.ring3 = this.ring3;
         _loc1_.ring4 = this.ring4;
         _loc1_.belt = this.belt;
         _loc1_.weapon = this.weapon;
         _loc1_.lingQiFace = this.lingQiFace;
         _loc1_.lingQiColor = this.lingQiColor;
         return _loc1_;
      }
      
      public function get nacklace() : int
      {
         return this._nacklace;
      }
      
      public function get charXRight() : Number
      {
         return this._crtCharXRight;
      }
      
      public function getCurrentFrameSnapshot() : Object
      {
         if(this.ci && this.ci.bmd)
         {
            return {
               "bitmapData":this.ci.bmd,
               "originX":this.ci.bmp.x,
               "originY":this.ci.bmp.y,
               "scaleX":scaleX
            };
         }
         return null;
      }
      
      private function reanderLingQi() : void
      {
         var _loc3_:BitmapData = null;
         var _loc1_:Object = this._skinLingQiObj;
         if(_loc1_)
         {
            if(!this.ciAfterImage)
            {
               this.ciAfterImage = new CharacterItem();
               this.ciAfterImage.alpha = 0.7;
               this.ciAfterImage.mouseChildren = this.ciAfterImage.mouseEnabled = false;
            }
            if(!this.ciAfterImage.parent)
            {
               addChild(this.ciAfterImage);
            }
            this.ciAfterImage.visible = this._showLingQi;
            var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,[Action.ActionName[_action],_frame + "","body"]);
            if(ObjectAccessor.getFromObject(_loc2_,"origin"))
            {
               _loc3_ = SwfLibManager.getInstance().getBitmapDataFromClassName(ObjectAccessor.getFromObject(_loc2_,["value","className"]));
               if(_loc3_ == null)
               {
                  this._waitAfterimageRes = true;
                  this.ciAfterImage.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_CHAR);
                  this.ciAfterImage.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_CHAR));
                  this.updateLingQiEffectDisplay(this.ciAfterImage.bmd,ObjectAccessor.getFromObject(_loc2_,"origin"));
                  this.applyLingQiColor(this.ciAfterImage);
                  SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(ObjectAccessor.getFromObject(_loc2_,["value","swfName"])));
               }
               else
               {
                  this._waitAfterimageRes = false;
                  this.ciAfterImage.data = _loc3_;
                  this.ciAfterImage.setOrigin(ObjectAccessor.getFromObject(_loc2_,"origin"));
                  this.updateLingQiEffectDisplay(_loc3_,ObjectAccessor.getFromObject(_loc2_,"origin"));
                  this.applyLingQiColor(this.ciAfterImage);
               }
            }
            return;
         }
         this.removeLingQiEffectChildren();
      }
      
      public function refreshLingQiAppearance() : void
      {
         this.reanderLingQi();
         if(this.ciAfterImage)
         {
            this.applyLingQiColor(this.ciAfterImage);
         }
         if(this.ciAfterGlow)
         {
            this.applyLingQiColor(this.ciAfterGlow);
         }
         _invalid = true;
      }
      
      private function createLingQiEffectChildren() : void
      {
         if(!this.ciAfterGlow)
         {
            this.ciAfterGlow = new CharacterItem();
            this.ciAfterGlow.alpha = 0.28;
            this.ciAfterGlow.blendMode = BlendMode.ADD;
            this.ciAfterGlow.mouseChildren = this.ciAfterGlow.mouseEnabled = false;
         }
         if(!this.ciAfterTrailFar)
         {
            this.ciAfterTrailFar = new CharacterItem();
            this.ciAfterTrailFar.alpha = 0.12;
            this.ciAfterTrailFar.blendMode = BlendMode.SCREEN;
            this.ciAfterTrailFar.mouseChildren = this.ciAfterTrailFar.mouseEnabled = false;
         }
         if(!this.ciAfterTrailNear)
         {
            this.ciAfterTrailNear = new CharacterItem();
            this.ciAfterTrailNear.alpha = 0.18;
            this.ciAfterTrailNear.blendMode = BlendMode.SCREEN;
            this.ciAfterTrailNear.mouseChildren = this.ciAfterTrailNear.mouseEnabled = false;
         }
         if(!this.lingQiSweepContainer)
         {
            this.lingQiSweepContainer = new Sprite();
            this.lingQiSweepContainer.blendMode = BlendMode.SCREEN;
            this.lingQiSweepContainer.mouseChildren = this.lingQiSweepContainer.mouseEnabled = false;
            this.lingQiSweepContainer.cacheAsBitmap = true;
         }
         if(!this.lingQiSweep)
         {
            this.lingQiSweep = new Shape();
            this.lingQiSweep.blendMode = BlendMode.SCREEN;
            this.lingQiSweepContainer.addChild(this.lingQiSweep);
         }
         if(!this.lingQiSweepMask)
         {
            this.lingQiSweepMask = new CharacterItem();
            this.lingQiSweepMask.visible = false;
            this.lingQiSweepMask.mouseChildren = this.lingQiSweepMask.mouseEnabled = false;
            this.lingQiSweepMask.cacheAsBitmap = true;
         }
         if(!this.lingQiSparkleContainer)
         {
            this.lingQiSparkleContainer = new Sprite();
            this.lingQiSparkleContainer.blendMode = BlendMode.SCREEN;
            this.lingQiSparkleContainer.mouseChildren = this.lingQiSparkleContainer.mouseEnabled = false;
         }
         if(!this.lingQiSparkles)
         {
            this.lingQiSparkles = [];
            this.createLingQiSparkles();
         }
         if(!this.lingQiAura)
         {
            this.lingQiAura = new Shape();
            this.lingQiAura.blendMode = BlendMode.ADD;
         }
         if(!this.lingQiParticleContainer)
         {
            this.lingQiParticleContainer = new Sprite();
            this.lingQiParticleContainer.blendMode = BlendMode.SCREEN;
            this.lingQiParticleContainer.mouseChildren = this.lingQiParticleContainer.mouseEnabled = false;
         }
         if(!this.lingQiParticles)
         {
            this.lingQiParticles = [];
            this.createLingQiParticles();
         }
         if(!this.lingQiEmberContainer)
         {
            this.lingQiEmberContainer = new Sprite();
            this.lingQiEmberContainer.blendMode = BlendMode.ADD;
            this.lingQiEmberContainer.mouseChildren = this.lingQiEmberContainer.mouseEnabled = false;
         }
         if(!this.lingQiEmbers)
         {
            this.lingQiEmbers = [];
            this.createLingQiEmbers();
         }
         this.lingQiSweepContainer.mask = this.lingQiSweepMask;
         if(!this.lingQiMist)
         {
            this.lingQiMist = new Shape();
            this.lingQiMist.blendMode = BlendMode.SCREEN;
         }
         if(!this.lingQiRipple)
         {
            this.lingQiRipple = new Shape();
            this.lingQiRipple.blendMode = BlendMode.ADD;
         }
         if(!this.lingQiDualSweep)
         {
            this.lingQiDualSweep = new Shape();
            this.lingQiDualSweep.blendMode = BlendMode.SCREEN;
            this.lingQiSweepContainer.addChild(this.lingQiDualSweep);
         }
         if(this.ciAfterImage && !this.ciAfterImage.parent)
         {
            addChild(this.ciAfterImage);
         }
         if(this.ciAfterImage && !this.lingQiMist.parent)
         {
            addChildAt(this.lingQiMist,getChildIndex(this.ciAfterImage));
         }
         if(this.ciAfterImage && !this.lingQiRipple.parent)
         {
            addChildAt(this.lingQiRipple,getChildIndex(this.ciAfterImage));
         }
         if(this.ciAfterImage && !this.lingQiAura.parent)
         {
            addChildAt(this.lingQiAura,getChildIndex(this.ciAfterImage));
         }
         if(this.ciAfterImage && !this.ciAfterTrailFar.parent)
         {
            addChildAt(this.ciAfterTrailFar,getChildIndex(this.ciAfterImage));
         }
         if(this.ciAfterImage && !this.ciAfterTrailNear.parent)
         {
            addChildAt(this.ciAfterTrailNear,getChildIndex(this.ciAfterImage));
         }
         if(this.ciAfterImage && !this.ciAfterGlow.parent)
         {
            addChildAt(this.ciAfterGlow,getChildIndex(this.ciAfterImage));
         }
         if(!this.lingQiSweepContainer.parent)
         {
            addChild(this.lingQiSweepContainer);
         }
         if(!this.lingQiSweepMask.parent)
         {
            addChild(this.lingQiSweepMask);
         }
         if(!this.lingQiSparkleContainer.parent)
         {
            addChild(this.lingQiSparkleContainer);
         }
         if(!this.lingQiParticleContainer.parent)
         {
            addChild(this.lingQiParticleContainer);
         }
         if(!this.lingQiEmberContainer.parent)
         {
            addChild(this.lingQiEmberContainer);
         }
      }
      
      private function updateLingQiEffectDisplay(param1:BitmapData, param2:Object) : void
      {
         var _loc3_:Object = null;
         var _loc4_:Number = Number(NaN);
         var _loc5_:Number = Number(NaN);
         var _loc6_:Matrix = null;
         if(param1 == null)
         {
            return;
         }
         this.createLingQiEffectChildren();
         _loc3_ = param2 != null ? param2 : {
            "x":0,
            "y":0
         };
         this.ciAfterGlow.data = param1;
         this.ciAfterGlow.setOrigin(_loc3_);
         this.applyLingQiColor(this.ciAfterGlow);
         this.lingQiSweepMask.data = param1;
         this.lingQiSweepMask.setOrigin(_loc3_);
         this.lingQiSweepContainer.x = -_loc3_.x;
         this.lingQiSweepContainer.y = -_loc3_.y;
         this.ciAfterTrailFar.data = param1;
         this.ciAfterTrailFar.setOrigin(_loc3_);
         this.applyLingQiColor(this.ciAfterTrailFar);
         this.ciAfterTrailNear.data = param1;
         this.ciAfterTrailNear.setOrigin(_loc3_);
         this.applyLingQiColor(this.ciAfterTrailNear);
         this.lingQiEffectWidth = param1.width;
         this.lingQiEffectHeight = param1.height;
         this.lingQiSparkleContainer.x = -_loc3_.x;
         this.lingQiSparkleContainer.y = -_loc3_.y;
         this.lingQiParticleContainer.x = -_loc3_.x;
         this.lingQiParticleContainer.y = -_loc3_.y;
         this.lingQiEmberContainer.x = -_loc3_.x;
         this.lingQiEmberContainer.y = -_loc3_.y;
         this.drawLingQiMist(param1.width,param1.height,-_loc3_.x,-_loc3_.y);
         this.drawLingQiRipple(param1.width,param1.height,-_loc3_.x + param1.width * 0.5,-_loc3_.y + param1.height * 0.5);
         this.drawLingQiAura(param1.width,param1.height,-_loc3_.x + param1.width * 0.5,-_loc3_.y + param1.height * 0.5);
         _loc4_ = Math.max(10,param1.width * 0.42);
         _loc5_ = param1.height * 1.9;
         this.lingQiSweep.graphics.clear();
         _loc6_ = new Matrix();
         _loc6_.createGradientBox(_loc4_,_loc5_,0,0,0);
         this.lingQiSweep.graphics.beginGradientFill(GradientType.LINEAR,[16777215,16775116,16761259,16748288],[0,0.92,0.58,0],[0,90,190,255],_loc6_);
         this.lingQiSweep.graphics.drawRect(0,0,_loc4_,_loc5_);
         this.lingQiSweep.graphics.endFill();
         this.lingQiDualSweep.graphics.clear();
         this.lingQiDualSweep.graphics.beginGradientFill(GradientType.LINEAR,[16777215,16774296,16752640,16744448],[0,0.84,0.46,0],[0,85,180,255],_loc6_);
         this.lingQiDualSweep.graphics.drawRect(0,0,Math.max(6,_loc4_ * 0.72),_loc5_ * 0.94);
         this.lingQiDualSweep.graphics.endFill();
         this.lingQiSweep.rotation = -38;
         this.lingQiSweep.y = -param1.height * 0.2;
         this.lingQiDualSweep.rotation = -38;
         this.lingQiDualSweep.y = -param1.height * 0.08;
         this.lingQiSweepMinX = -_loc4_ - param1.width * 0.25;
         this.lingQiSweepMaxX = param1.width + _loc4_ * 0.65;
         if(this.lingQiSweep.x < this.lingQiSweepMinX || this.lingQiSweep.x > this.lingQiSweepMaxX)
         {
            this.lingQiSweep.x = this.lingQiSweepMinX;
         }
         this.lingQiDualSweep.x = this.lingQiSweepMinX - 10;
         this.resetLingQiSparkles();
         this.resetLingQiParticles();
         this.resetLingQiEmbers();
         this.updateLingQiEffectVisibility();
      }
      
      private function updateLingQiEffectVisibility() : void
      {
         var _loc1_:Boolean = this._showLingQi && this._skinLingQiObj != null;
         var _loc2_:Boolean = _loc1_ && this.isLingQiGlowEffectEnabled();
         var _loc3_:Boolean = _loc1_ && this.isLingQiSweepEffectEnabled();
         var _loc4_:Boolean = _loc1_ && this.isLingQiTrailEffectEnabled();
         var _loc5_:Boolean = _loc1_ && this.isLingQiSparkleEffectEnabled();
         var _loc6_:Boolean = _loc1_ && this.isLingQiAuraEffectEnabled();
         var _loc7_:Boolean = _loc1_ && this.isLingQiParticlesEffectEnabled();
         var _loc8_:Boolean = _loc1_ && this.isLingQiMistEffectEnabled();
         var _loc9_:Boolean = _loc1_ && this.isLingQiRippleEffectEnabled();
         var _loc10_:Boolean = _loc1_ && this.isLingQiEmberEffectEnabled();
         var _loc11_:Boolean = _loc1_ && this.isLingQiDualSweepEffectEnabled();
         if(this.ciAfterImage)
         {
            this.ciAfterImage.visible = _loc1_;
            if(!this.isLingQiPulseEffectEnabled() && !this.isLingQiGlowEffectEnabled() && !this.isLingQiOutlineEffectEnabled())
            {
               this.ciAfterImage.alpha = 0.7;
               this.ciAfterImage.scaleX = this.ciAfterImage.scaleY = 1;
               this.ciAfterImage.filters = null;
            }
         }
         if(this.ciAfterGlow)
         {
            this.ciAfterGlow.visible = _loc2_;
            if(!_loc2_)
            {
               this.ciAfterGlow.alpha = 0.28;
               this.ciAfterGlow.scaleX = this.ciAfterGlow.scaleY = 1;
               this.ciAfterGlow.filters = null;
            }
         }
         if(this.lingQiSweepContainer)
         {
            this.lingQiSweepContainer.visible = _loc3_;
         }
         if(this.lingQiDualSweep)
         {
            this.lingQiDualSweep.visible = _loc11_;
            if(!_loc11_)
            {
               this.lingQiDualSweep.alpha = 0;
            }
         }
         if(this.ciAfterTrailFar)
         {
            this.ciAfterTrailFar.visible = _loc4_;
            if(!_loc4_)
            {
               this.ciAfterTrailFar.alpha = 0.12;
               this.ciAfterTrailFar.scaleX = this.ciAfterTrailFar.scaleY = 1;
               this.ciAfterTrailFar.filters = null;
               this.ciAfterTrailFar.x = 0;
               this.ciAfterTrailFar.y = 0;
            }
         }
         if(this.ciAfterTrailNear)
         {
            this.ciAfterTrailNear.visible = _loc4_;
            if(!_loc4_)
            {
               this.ciAfterTrailNear.alpha = 0.18;
               this.ciAfterTrailNear.scaleX = this.ciAfterTrailNear.scaleY = 1;
               this.ciAfterTrailNear.filters = null;
               this.ciAfterTrailNear.x = 0;
               this.ciAfterTrailNear.y = 0;
            }
         }
         if(this.lingQiSparkleContainer)
         {
            this.lingQiSparkleContainer.visible = _loc5_;
         }
         if(this.lingQiAura)
         {
            this.lingQiAura.visible = _loc6_;
            if(!_loc6_)
            {
               this.lingQiAura.alpha = 0;
               this.lingQiAura.scaleX = this.lingQiAura.scaleY = 1;
            }
         }
         if(this.lingQiParticleContainer)
         {
            this.lingQiParticleContainer.visible = _loc7_;
         }
         if(this.lingQiMist)
         {
            this.lingQiMist.visible = _loc8_;
            if(!_loc8_)
            {
               this.lingQiMist.alpha = 0;
               this.lingQiMist.scaleX = this.lingQiMist.scaleY = 1;
            }
         }
         if(this.lingQiRipple)
         {
            this.lingQiRipple.visible = _loc9_;
            if(!_loc9_)
            {
               this.lingQiRipple.alpha = 0;
               this.lingQiRipple.scaleX = this.lingQiRipple.scaleY = 1;
            }
         }
         if(this.lingQiEmberContainer)
         {
            this.lingQiEmberContainer.visible = _loc10_;
         }
      }
      
      private function updateLingQiEffectMotion(param1:int) : void
      {
         var _loc2_:Number = Number(NaN);
         var _loc3_:Number = Number(NaN);
         var _loc4_:Number = Number(NaN);
         if(!this.ciAfterImage || !this.ciAfterImage.visible)
         {
            return;
         }
         if(!this.hasAnyLingQiExtraEffectEnabled())
         {
            this.ciAfterImage.alpha = 0.7;
            this.ciAfterImage.scaleX = this.ciAfterImage.scaleY = 1;
            this.ciAfterImage.filters = null;
            if(this.ciAfterGlow)
            {
               this.ciAfterGlow.alpha = 0.28;
               this.ciAfterGlow.scaleX = this.ciAfterGlow.scaleY = 1;
               this.ciAfterGlow.filters = null;
            }
            if(this.lingQiSweep)
            {
               this.lingQiSweep.x = this.lingQiSweepMinX;
               this.lingQiSweep.alpha = 0;
            }
            if(this.lingQiDualSweep)
            {
               this.lingQiDualSweep.x = this.lingQiSweepMinX;
               this.lingQiDualSweep.alpha = 0;
            }
            this.resetLingQiTrail();
            this.resetLingQiSparkles();
            this.resetLingQiParticles();
            this.resetLingQiEmbers();
            if(this.lingQiAura)
            {
               this.lingQiAura.alpha = 0;
               this.lingQiAura.scaleX = this.lingQiAura.scaleY = 1;
            }
            if(this.lingQiMist)
            {
               this.lingQiMist.alpha = 0;
               this.lingQiMist.scaleX = this.lingQiMist.scaleY = 1;
            }
            if(this.lingQiRipple)
            {
               this.lingQiRipple.alpha = 0;
               this.lingQiRipple.scaleX = this.lingQiRipple.scaleY = 1;
            }
            return;
         }
         this.lingQiEffectTick += param1 * 0.006;
         _loc2_ = (Math.sin(this.lingQiEffectTick) + 1) * 0.5;
         _loc3_ = (Math.cos(this.lingQiEffectTick * 1.3) + 1) * 0.5;
         _loc4_ = (Math.sin(this.lingQiEffectTick * 1.8) + 1) * 0.5;
         this.ciAfterImage.alpha = this.isLingQiPulseEffectEnabled() ? 0.54 + _loc2_ * 0.2 : 0.7;
         this.ciAfterImage.scaleX = this.ciAfterImage.scaleY = this.isLingQiPulseEffectEnabled() ? 1 + _loc2_ * 0.025 : 1;
         this.ciAfterImage.filters = this.buildLingQiImageFilters(_loc2_);
         if(this.ciAfterGlow)
         {
            this.ciAfterGlow.alpha = this.isLingQiGlowEffectEnabled() ? 0.12 + _loc3_ * 0.26 : 0.28;
            this.ciAfterGlow.scaleX = this.ciAfterGlow.scaleY = this.isLingQiGlowEffectEnabled() ? 1.02 + _loc2_ * 0.06 : 1;
            this.ciAfterGlow.filters = this.isLingQiGlowEffectEnabled() ? [new GlowFilter(16763858,0.48 + _loc2_ * 0.28,18 + _loc2_ * 10,18 + _loc2_ * 10,1.4 + _loc2_ * 1.2,1),new GlowFilter(16746632,0.2 + _loc3_ * 0.24,34,34,1.1,1),new BlurFilter(1.5,1.5)] : null;
         }
         if(this.lingQiSweep)
         {
            if(this.isLingQiSweepEffectEnabled())
            {
               this.lingQiSweep.x += param1 * 0.06;
               if(this.lingQiSweep.x > this.lingQiSweepMaxX)
               {
                  this.lingQiSweep.x = this.lingQiSweepMinX;
               }
               this.lingQiSweep.alpha = 0.38 + _loc2_ * 0.18;
            }
            else
            {
               this.lingQiSweep.x = this.lingQiSweepMinX;
               this.lingQiSweep.alpha = 0;
            }
         }
         if(this.lingQiDualSweep)
         {
            if(this.isLingQiDualSweepEffectEnabled())
            {
               this.lingQiDualSweep.x += param1 * 0.082;
               if(this.lingQiDualSweep.x > this.lingQiSweepMaxX + 10)
               {
                  this.lingQiDualSweep.x = this.lingQiSweepMinX - 16;
               }
               this.lingQiDualSweep.alpha = 0.2 + _loc3_ * 0.16;
            }
            else
            {
               this.lingQiDualSweep.x = this.lingQiSweepMinX;
               this.lingQiDualSweep.alpha = 0;
            }
         }
         if(this.isLingQiTrailEffectEnabled())
         {
            this.updateLingQiTrail(_loc2_,_loc3_,_loc4_);
         }
         else
         {
            this.resetLingQiTrail();
         }
         if(this.isLingQiSparkleEffectEnabled())
         {
            this.updateLingQiSparkles(_loc2_,_loc4_);
         }
         else
         {
            this.resetLingQiSparkles();
         }
         if(this.isLingQiAuraEffectEnabled())
         {
            this.updateLingQiAura(_loc2_,_loc3_,_loc4_);
         }
         else if(this.lingQiAura)
         {
            this.lingQiAura.alpha = 0;
            this.lingQiAura.scaleX = this.lingQiAura.scaleY = 1;
         }
         if(this.isLingQiParticlesEffectEnabled())
         {
            this.updateLingQiParticles(_loc2_,_loc4_);
         }
         else
         {
            this.resetLingQiParticles();
         }
         if(this.isLingQiEmberEffectEnabled())
         {
            this.updateLingQiEmbers(_loc2_,_loc4_);
         }
         else
         {
            this.resetLingQiEmbers();
         }
         if(this.isLingQiMistEffectEnabled())
         {
            this.updateLingQiMist(_loc2_,_loc3_,_loc4_);
         }
         else if(this.lingQiMist)
         {
            this.lingQiMist.alpha = 0;
            this.lingQiMist.scaleX = this.lingQiMist.scaleY = 1;
         }
         if(this.isLingQiRippleEffectEnabled())
         {
            this.updateLingQiRipple(_loc2_,_loc3_,_loc4_);
         }
         else if(this.lingQiRipple)
         {
            this.lingQiRipple.alpha = 0;
            this.lingQiRipple.scaleX = this.lingQiRipple.scaleY = 1;
         }
      }
      
      private function removeLingQiEffectChildren() : void
      {
         if(Boolean(this.ciAfterImage) && Boolean(this.ciAfterImage.parent))
         {
            this.ciAfterImage.filters = null;
            removeChild(this.ciAfterImage);
         }
         if(Boolean(this.ciAfterGlow) && Boolean(this.ciAfterGlow.parent))
         {
            this.ciAfterGlow.filters = null;
            removeChild(this.ciAfterGlow);
         }
         if(Boolean(this.ciAfterTrailFar) && Boolean(this.ciAfterTrailFar.parent))
         {
            this.ciAfterTrailFar.filters = null;
            removeChild(this.ciAfterTrailFar);
         }
         if(Boolean(this.ciAfterTrailNear) && Boolean(this.ciAfterTrailNear.parent))
         {
            this.ciAfterTrailNear.filters = null;
            removeChild(this.ciAfterTrailNear);
         }
         if(Boolean(this.lingQiSweepContainer) && Boolean(this.lingQiSweepContainer.parent))
         {
            removeChild(this.lingQiSweepContainer);
         }
         if(Boolean(this.lingQiSweepMask) && Boolean(this.lingQiSweepMask.parent))
         {
            removeChild(this.lingQiSweepMask);
         }
         if(Boolean(this.lingQiSparkleContainer) && Boolean(this.lingQiSparkleContainer.parent))
         {
            removeChild(this.lingQiSparkleContainer);
         }
         if(Boolean(this.lingQiAura) && Boolean(this.lingQiAura.parent))
         {
            removeChild(this.lingQiAura);
         }
         if(Boolean(this.lingQiParticleContainer) && Boolean(this.lingQiParticleContainer.parent))
         {
            removeChild(this.lingQiParticleContainer);
         }
         if(Boolean(this.lingQiEmberContainer) && Boolean(this.lingQiEmberContainer.parent))
         {
            removeChild(this.lingQiEmberContainer);
         }
         if(Boolean(this.lingQiMist) && Boolean(this.lingQiMist.parent))
         {
            removeChild(this.lingQiMist);
         }
         if(Boolean(this.lingQiRipple) && Boolean(this.lingQiRipple.parent))
         {
            removeChild(this.lingQiRipple);
         }
      }
      
      private function buildLingQiImageFilters(param1:Number) : Array
      {
         var _loc2_:Array = [];
         if(this.isLingQiGlowEffectEnabled())
         {
            _loc2_.push(new GlowFilter(16767133,0.2 + param1 * 0.28,8 + param1 * 6,8 + param1 * 6,1.2 + param1 * 1.1,1));
         }
         if(this.isLingQiOutlineEffectEnabled())
         {
            _loc2_.push(new GlowFilter(16774374,0.32 + param1 * 0.18,5 + param1 * 2,5 + param1 * 2,1.5,1,false,false));
         }
         return _loc2_.length > 0 ? _loc2_ : null;
      }
      
      private function drawLingQiAura(param1:Number, param2:Number, param3:Number, param4:Number) : void
      {
         var _loc5_:Matrix = null;
         var _loc6_:Number = Math.max(22,param1 * 0.9);
         var _loc7_:Number = Math.max(18,param2 * 0.62);
         if(!this.lingQiAura)
         {
            return;
         }
         this.lingQiAura.graphics.clear();
         _loc5_ = new Matrix();
         _loc5_.createGradientBox(_loc6_,_loc7_,0,param3 - _loc6_ * 0.5,param4 - _loc7_ * 0.5);
         this.lingQiAura.graphics.lineStyle(2,16771240,0.55);
         this.lingQiAura.graphics.beginGradientFill(GradientType.RADIAL,[16777164,16765562,16744448],[0.34,0.14,0],[0,160,255],_loc5_);
         this.lingQiAura.graphics.drawEllipse(param3 - _loc6_ * 0.5,param4 - _loc7_ * 0.5,_loc6_,_loc7_);
         this.lingQiAura.graphics.endFill();
      }
      
      private function drawLingQiMist(param1:Number, param2:Number, param3:Number, param4:Number) : void
      {
         var _loc5_:Matrix = null;
         if(!this.lingQiMist)
         {
            return;
         }
         this.lingQiMist.graphics.clear();
         _loc5_ = new Matrix();
         _loc5_.createGradientBox(Math.max(28,param1 * 1.12),Math.max(20,param2 * 0.56),0,param3 - param1 * 0.06,param4 + param2 * 0.3);
         this.lingQiMist.graphics.beginGradientFill(GradientType.RADIAL,[16775116,16764866,16744448],[0.24,0.1,0],[0,150,255],_loc5_);
         this.lingQiMist.graphics.drawEllipse(param3 - param1 * 0.06,param4 + param2 * 0.36,param1 * 1.12,param2 * 0.36);
         this.lingQiMist.graphics.endFill();
      }
      
      private function drawLingQiRipple(param1:Number, param2:Number, param3:Number, param4:Number) : void
      {
         if(!this.lingQiRipple)
         {
            return;
         }
         this.lingQiRipple.graphics.clear();
         this.lingQiRipple.graphics.lineStyle(2,16772057,0.8);
         this.lingQiRipple.graphics.drawEllipse(param3 - param1 * 0.52,param4 - param2 * 0.34,param1 * 1.04,param2 * 0.68);
      }
      
      private function createLingQiSparkles() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:int = 0;
         while(_loc2_ < 6)
         {
            _loc1_ = new Sprite();
            _loc1_.graphics.beginFill(16777215,1);
            _loc1_.graphics.drawRect(-0.5,-3,1,6);
            _loc1_.graphics.drawRect(-3,-0.5,6,1);
            _loc1_.graphics.endFill();
            _loc1_.blendMode = BlendMode.SCREEN;
            _loc1_.filters = [new GlowFilter(16770484,0.9,4,4,1.6,1)];
            this.lingQiSparkleContainer.addChild(_loc1_);
            this.lingQiSparkles.push(_loc1_);
            _loc2_++;
         }
      }
      
      private function resetLingQiSparkles() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Sprite = null;
         if(!this.lingQiSparkles)
         {
            return;
         }
         _loc1_ = 0;
         while(_loc1_ < this.lingQiSparkles.length)
         {
            _loc2_ = this.lingQiSparkles[_loc1_] as Sprite;
            if(_loc2_)
            {
               this.resetLingQiSparkle(_loc2_,true);
            }
            _loc1_++;
         }
      }
      
      private function resetLingQiSparkle(param1:Sprite, param2:Boolean = false) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Number = Number(NaN);
         var _loc5_:Number = Number(NaN);
         if(!param1)
         {
            return;
         }
         _loc3_ = int(Math.random() * 4);
         _loc4_ = 2 + Math.random() * Math.max(6,this.lingQiEffectWidth - 4);
         _loc5_ = 2 + Math.random() * Math.max(6,this.lingQiEffectHeight - 4);
         if(_loc3_ == 0)
         {
            param1.x = _loc4_;
            param1.y = 1 + Math.random() * 4;
         }
         else if(_loc3_ == 1)
         {
            param1.x = _loc4_;
            param1.y = this.lingQiEffectHeight - 1 - Math.random() * 4;
         }
         else if(_loc3_ == 2)
         {
            param1.x = 1 + Math.random() * 4;
            param1.y = _loc5_;
         }
         else
         {
            param1.x = this.lingQiEffectWidth - 1 - Math.random() * 4;
            param1.y = _loc5_;
         }
         param1.alpha = param2 ? 0.1 + Math.random() * 0.14 : 0.34 + Math.random() * 0.46;
         param1.scaleX = param1.scaleY = 0.7 + Math.random() * 0.8;
         param1.rotation = Math.random() * 180;
      }
      
      private function updateLingQiSparkles(param1:Number, param2:Number) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Sprite = null;
         if(!this.lingQiSparkles)
         {
            return;
         }
         _loc3_ = 0;
         while(_loc3_ < this.lingQiSparkles.length)
         {
            _loc4_ = this.lingQiSparkles[_loc3_] as Sprite;
            if(_loc4_)
            {
               _loc4_.alpha *= 0.92;
               _loc4_.scaleX = _loc4_.scaleY = Math.max(0.6,_loc4_.scaleX * 0.988);
               if(_loc4_.alpha < 0.08 && Math.random() > 0.86 - param2 * 0.1)
               {
                  this.resetLingQiSparkle(_loc4_);
               }
            }
            _loc3_++;
         }
      }
      
      private function createLingQiParticles() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:int = 0;
         while(_loc2_ < 10)
         {
            _loc1_ = new Sprite();
            _loc1_.graphics.beginFill(16775116,1);
            _loc1_.graphics.drawCircle(0,0,1.6 + Math.random() * 1.4);
            _loc1_.graphics.endFill();
            _loc1_.blendMode = BlendMode.SCREEN;
            _loc1_.filters = [new GlowFilter(16770484,0.85,6,6,1.2,1)];
            this.lingQiParticleContainer.addChild(_loc1_);
            this.lingQiParticles.push(_loc1_);
            _loc2_++;
         }
      }
      
      private function createLingQiEmbers() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            _loc1_ = new Sprite();
            _loc1_.graphics.beginFill(16757504,1);
            _loc1_.graphics.drawCircle(0,0,1.1 + Math.random());
            _loc1_.graphics.endFill();
            _loc1_.blendMode = BlendMode.ADD;
            _loc1_.filters = [new GlowFilter(16764416,0.9,5,5,1.3,1)];
            this.lingQiEmberContainer.addChild(_loc1_);
            this.lingQiEmbers.push(_loc1_);
            _loc2_++;
         }
      }
      
      private function resetLingQiParticles() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Sprite = null;
         if(!this.lingQiParticles)
         {
            return;
         }
         _loc1_ = 0;
         while(_loc1_ < this.lingQiParticles.length)
         {
            _loc2_ = this.lingQiParticles[_loc1_] as Sprite;
            if(_loc2_)
            {
               this.resetLingQiParticle(_loc2_,true);
            }
            _loc1_++;
         }
      }
      
      private function resetLingQiEmbers() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Sprite = null;
         if(!this.lingQiEmbers)
         {
            return;
         }
         _loc1_ = 0;
         while(_loc1_ < this.lingQiEmbers.length)
         {
            _loc2_ = this.lingQiEmbers[_loc1_] as Sprite;
            if(_loc2_)
            {
               this.resetLingQiEmber(_loc2_,true);
            }
            _loc1_++;
         }
      }
      
      private function resetLingQiParticle(param1:Sprite, param2:Boolean = false) : void
      {
         if(!param1)
         {
            return;
         }
         param1.x = 2 + Math.random() * Math.max(6,this.lingQiEffectWidth - 4);
         param1.y = this.lingQiEffectHeight * (0.4 + Math.random() * 0.55);
         param1.alpha = param2 ? 0.08 + Math.random() * 0.12 : 0.2 + Math.random() * 0.3;
         param1.scaleX = param1.scaleY = 0.8 + Math.random() * 1.2;
         param1.rotation = Math.random() * 360;
      }
      
      private function resetLingQiEmber(param1:Sprite, param2:Boolean = false) : void
      {
         if(!param1)
         {
            return;
         }
         param1.x = 3 + Math.random() * Math.max(6,this.lingQiEffectWidth - 6);
         param1.y = this.lingQiEffectHeight * (0.62 + Math.random() * 0.28);
         param1.alpha = param2 ? 0.06 + Math.random() * 0.1 : 0.18 + Math.random() * 0.26;
         param1.scaleX = param1.scaleY = 0.78 + Math.random() * 0.8;
      }
      
      private function updateLingQiParticles(param1:Number, param2:Number) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Sprite = null;
         if(!this.lingQiParticles)
         {
            return;
         }
         _loc3_ = 0;
         while(_loc3_ < this.lingQiParticles.length)
         {
            _loc4_ = this.lingQiParticles[_loc3_] as Sprite;
            if(_loc4_)
            {
               _loc4_.y -= 0.35 + Math.random() * 0.25;
               _loc4_.x += -0.25 + Math.random() * 0.5;
               _loc4_.alpha *= 0.988;
               _loc4_.rotation += 1.5 + Math.random() * 3;
               if(_loc4_.alpha < 0.05 || _loc4_.y < -4)
               {
                  this.resetLingQiParticle(_loc4_);
               }
            }
            _loc3_++;
         }
      }
      
      private function updateLingQiEmbers(param1:Number, param2:Number) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Sprite = null;
         if(!this.lingQiEmbers)
         {
            return;
         }
         _loc3_ = 0;
         while(_loc3_ < this.lingQiEmbers.length)
         {
            _loc4_ = this.lingQiEmbers[_loc3_] as Sprite;
            if(_loc4_)
            {
               _loc4_.y -= 0.55 + Math.random() * 0.35;
               _loc4_.x += -0.35 + Math.random() * 0.7;
               _loc4_.alpha *= 0.972;
               if(_loc4_.alpha < 0.04 || _loc4_.y < this.lingQiEffectHeight * 0.18)
               {
                  this.resetLingQiEmber(_loc4_);
               }
            }
            _loc3_++;
         }
      }
      
      private function updateLingQiTrail(param1:Number, param2:Number, param3:Number) : void
      {
         if(this.ciAfterTrailFar)
         {
            this.ciAfterTrailFar.alpha = 0.08 + param2 * 0.12;
            this.ciAfterTrailFar.x = -3 - param1 * 4;
            this.ciAfterTrailFar.y = 2 + param3 * 2;
            this.ciAfterTrailFar.scaleX = this.ciAfterTrailFar.scaleY = 1.03 + param1 * 0.035;
            this.ciAfterTrailFar.filters = [new BlurFilter(3,3),new GlowFilter(16759626,0.2 + param2 * 0.2,16,16,1.1,1)];
         }
         if(this.ciAfterTrailNear)
         {
            this.ciAfterTrailNear.alpha = 0.12 + param1 * 0.16;
            this.ciAfterTrailNear.x = -1 - param2 * 2;
            this.ciAfterTrailNear.y = 1 + param1 * 1.5;
            this.ciAfterTrailNear.scaleX = this.ciAfterTrailNear.scaleY = 1.015 + param3 * 0.03;
            this.ciAfterTrailNear.filters = [new BlurFilter(1.5,1.5),new GlowFilter(16771052,0.24 + param1 * 0.18,10,10,1.1,1)];
         }
      }
      
      private function updateLingQiAura(param1:Number, param2:Number, param3:Number) : void
      {
         if(!this.lingQiAura)
         {
            return;
         }
         this.lingQiAura.alpha = 0.18 + param2 * 0.26;
         this.lingQiAura.scaleX = this.lingQiAura.scaleY = 0.94 + param1 * 0.16;
         this.lingQiAura.filters = [new GlowFilter(16767673,0.26 + param1 * 0.24,16 + param3 * 8,16 + param3 * 8,1.3,1),new BlurFilter(1.5,1.5)];
      }
      
      private function updateLingQiMist(param1:Number, param2:Number, param3:Number) : void
      {
         if(!this.lingQiMist)
         {
            return;
         }
         this.lingQiMist.alpha = 0.1 + param2 * 0.12;
         this.lingQiMist.scaleX = 0.96 + param1 * 0.08;
         this.lingQiMist.scaleY = 0.92 + param3 * 0.08;
         this.lingQiMist.filters = [new BlurFilter(6 + param1 * 2,3 + param2 * 2)];
      }
      
      private function updateLingQiRipple(param1:Number, param2:Number, param3:Number) : void
      {
         if(!this.lingQiRipple)
         {
            return;
         }
         this.lingQiRipple.alpha = 0.12 + param1 * 0.18;
         this.lingQiRipple.scaleX = this.lingQiRipple.scaleY = 0.9 + param3 * 0.24;
         this.lingQiRipple.filters = [new GlowFilter(16770484,0.22 + param2 * 0.16,8,8,1.1,1)];
      }
      
      private function resetLingQiTrail() : void
      {
         if(this.ciAfterTrailFar)
         {
            this.ciAfterTrailFar.alpha = 0.12;
            this.ciAfterTrailFar.x = 0;
            this.ciAfterTrailFar.y = 0;
            this.ciAfterTrailFar.scaleX = this.ciAfterTrailFar.scaleY = 1;
            this.ciAfterTrailFar.filters = null;
         }
         if(this.ciAfterTrailNear)
         {
            this.ciAfterTrailNear.alpha = 0.18;
            this.ciAfterTrailNear.x = 0;
            this.ciAfterTrailNear.y = 0;
            this.ciAfterTrailNear.scaleX = this.ciAfterTrailNear.scaleY = 1;
            this.ciAfterTrailNear.filters = null;
         }
      }
      
      private function applyLingQiColor(param1:DisplayObject) : void
      {
         var _loc2_:DisplayObject = param1;
         var _loc3_:ColorTransform = null;
         if(param1 == null)
         {
            return;
         }
         if(param1 is CharacterItem)
         {
            _loc2_ = param1.bmp;
         }
         _loc3_ = this.getLingQiColorTransform();
         if(_loc3_ == null)
         {
            _loc2_.transform.colorTransform = new ColorTransform();
            return;
         }
         _loc2_.transform.colorTransform = _loc3_;
      }
      
      private function getLingQiColorTransform() : ColorTransform
      {
         var _loc1_:Object = null;
         if(this._lingQiColor <= 0 || !UIConfig.lingQiColorData)
         {
            return null;
         }
         for each(_loc1_ in UIConfig.lingQiColorData)
         {
            if(int(ObjectAccessor.getFromObject(_loc1_,"id")) == this._lingQiColor)
            {
               return new ColorTransform(this.getLingQiColorNumber(_loc1_,"redMul",1),this.getLingQiColorNumber(_loc1_,"greenMul",1),this.getLingQiColorNumber(_loc1_,"blueMul",1),1,this.getLingQiColorNumber(_loc1_,"redOffset",0),this.getLingQiColorNumber(_loc1_,"greenOffset",0),this.getLingQiColorNumber(_loc1_,"blueOffset",0),0);
            }
         }
         return null;
      }
      
      private function getLingQiColorNumber(param1:Object, param2:String, param3:Number) : Number
      {
         var _loc4_:* = ObjectAccessor.getFromObject(param1,param2);
         if(_loc4_ == null)
         {
            return param3;
         }
         return Number(_loc4_);
      }
      
      override public function get delay() : int
      {
         var _loc1_:Object = null;
         _loc1_ = ObjectAccessor.getFromObject(this.skinObj,[Action.ActionName[_action],_frame + ""]);
         var _loc2_:int = -1;
         _loc2_ = int(ObjectAccessor.getFromObject(_loc1_,"delay") || -1);
         if(Action.isActionAttack(action) && this._isPlayer)
         {
            _loc2_ = Math.floor(_loc2_ * 100 / this.attackSpeed);
         }
         return _loc2_;
      }
      
      public function get skin() : int
      {
         return this._skin;
      }
      
      override public function render() : void
      {
         var _loc3_:BitmapData = null;
         var _loc1_:Object = this.skinObj;
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,[Action.ActionName[_action],_frame + "","body"]);
         if(ObjectAccessor.getFromObject(_loc2_,"origin"))
         {
            _loc3_ = SwfLibManager.getInstance().getBitmapDataFromClassName(ObjectAccessor.getFromObject(_loc2_,["value","className"]));
            if(_loc3_ == null)
            {
               _waitingRes = true;
               this.ci.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_CHAR);
               this.ci.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_CHAR));
               this._crtCharXLeft = this._crtCharXRight = this._crtCharHeight = 0;
               SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(ObjectAccessor.getFromObject(_loc2_,["value","swfName"])));
            }
            else
            {
               _waitingRes = false;
               this.ci.data = _loc3_;
               this._crtCharHeight = _loc3_.height;
               this._crtCharXLeft = -this.ci.bmp.x;
               this._crtCharXRight = _loc3_.width + this.ci.bmp.x;
               this.ci.setOrigin(ObjectAccessor.getFromObject(_loc2_,"origin"));
            }
            if(!this._isPlayer)
            {
               (this.interactiveSprite as InteractivePNG).drawBitmapHitArea();
            }
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         tickLuminous(param1);
         if(_isPlaying)
         {
            _pastTime += param1;
            _loc2_ = this.delay;
            if(_pastTime > _loc2_)
            {
               if(frame >= this.totalFrames - 1)
               {
                  _actionEnd = true;
               }
               else
               {
                  _actionEnd = false;
               }
               if(_toLoopThisAction)
               {
                  if(this.totalFrames > 1)
                  {
                     if(frame >= this.totalFrames - 1)
                     {
                        gotoAndStop(0);
                     }
                     else
                     {
                        nextFrame();
                     }
                  }
               }
               else if(!_actionEnd)
               {
                  nextFrame();
               }
               _pastTime -= _loc2_;
            }
            else
            {
               _actionEnd = false;
            }
            _isPlaying = true;
         }
         if(_invalid || _waitingRes || this._waitAfterimageRes)
         {
            this.render();
            this.reanderLingQi();
            _invalid = false;
         }
         this.updateLingQiEffectMotion(param1);
      }
      
      public function get coat() : int
      {
         return this._coat;
      }
      
      public function set cap(param1:int) : void
      {
         this._cap = param1;
         _invalid = true;
      }
      
      public function get earrings() : int
      {
         return this._earrings;
      }
      
      public function set glove(param1:int) : void
      {
         this._glove = param1;
         _invalid = true;
      }
      
      override public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         return this.ci.bitmapHitTest();
      }
      
      public function set attackSpeed(param1:int) : void
      {
         this._attackSpeed = this._isPlayer ? Math.max(1,param1) : 100;
      }
      
      public function set pants(param1:int) : void
      {
         this._pants = param1;
         _invalid = true;
      }
      
      public function set face(param1:int) : void
      {
         this._face = param1;
         this.skinObj = ImgUtil.getImg(ImgType.M_Char,this._face);
         _invalid = true;
      }
      
      public function set shoes(param1:int) : void
      {
         this._shoes = param1;
         _invalid = true;
      }
      
      public function get pants() : int
      {
         return this._pants;
      }
      
      public function get attackSpeed() : int
      {
         return this._attackSpeed;
      }
      
      public function get cap() : int
      {
         return this._cap;
      }
      
      public function get shoes() : int
      {
         return this._shoes;
      }
      
      public function set nacklace(param1:int) : void
      {
         this._nacklace = param1;
         _invalid = true;
      }
      
      public function get charXLeft() : Number
      {
         return this._crtCharXLeft;
      }
      
      public function set skin(param1:int) : void
      {
         this._skin = param1;
         _invalid = true;
      }
      
      public function clearEquip() : void
      {
         this.skin = this.face = this.cap = this.nacklace = this.earrings = this.coat = this.lingQiFace = this.pants = this.shoes = this.glove = this.belt = this.weapon = this.ring1 = this.ring2 = this.ring3 = this.ring4 = -1;
         this.lingQiColor = 0;
      }
      
      override public function set direction(param1:int) : void
      {
         if(_direction == param1)
         {
            return;
         }
         _direction = param1;
         if(_direction == Direction.LEFT)
         {
            scaleX = -1;
         }
         else if(_flipable)
         {
            scaleX = 1;
         }
      }
   }
}

