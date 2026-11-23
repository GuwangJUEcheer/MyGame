package com.mxw.uifl.controls.sage
{
   import com.mxw.net.client.handlers.channel.SageProcessor;
   import com.mxw.uifl.base.controls.MUIComponent;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;

   public class SagePanel extends MUIComponent
   {

      private static const GOLD:uint = 16767363;

      private static const PALE:uint = 15136195;

      private static const GREEN:uint = 10412381;

      private static const ATTRIBUTE_NAMES:Array = ["生命","查克拉","攻击","防御","闪避","暴击","反弹","减伤"];

      private static const CHIPS_PER_PAGE:int = 4;

      private static const BANNER_WIDTH:int = 415;

      private static const BANNER_HEIGHT:int = 138;

      private var _banner:Sprite;

      private var _sigil:Sprite;

      private var _eyes:Shape;

      private var _motes:Shape;

      private var _burst:Shape;

      private var _title:TextField;

      private var _levelName:TextField;

      private var _stateText:TextField;

      private var _levelText:TextField;

      private var _pips:Shape;

      private var _unlimited:TextField;

      private var _energyBar:Shape;

      private var _energyText:TextField;

      private var _attributeBars:Shape;

      private var _attributeValues:Array;

      private var _hint:TextField;

      private var _levelButton:SageButton;

      private var _absorbButton:SageButton;

      private var _toggleButton:SageButton;

      private var _artHeader:TextField;

      private var _pageText:TextField;

      private var _previousButton:SageButton;

      private var _nextButton:SageButton;

      private var _chips:Sprite;

      private var _particles:Array;

      private var _status:Object;

      private var _page:int;

      private var _glow:Number;

      private var _burstTime:Number;

      private var _previousLevel:int;

      private var _previousActive:Boolean;

      public function SagePanel()
      {
         super();
      }

      override protected function createChildren() : void
      {
         setSize(421,367);
         setSkin(MPane_background);
         this._glow = 0;
         this._burstTime = 0;
         this._page = 0;
         this._previousLevel = -1;
         this._previousActive = false;
         this.createBanner();
         this.createLevelRow();
         this.createEnergyBar();
         this.createAttributes();
         this.createButtons();
         this.createArts();
         addEventListener(Event.ADDED_TO_STAGE,this.onAdded);
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         if(SageManager.getInstance().status != null)
         {
            this.showStatus(SageManager.getInstance().status);
         }
      }

      public function refresh() : void
      {
         SageProcessor.getInstance().request(SageProcessor.STATUS);
      }

      private function onAdded(param1:Event) : void
      {
         addEventListener(Event.ENTER_FRAME,this.onFrame);
      }

      private function onRemoved(param1:Event) : void
      {
         removeEventListener(Event.ENTER_FRAME,this.onFrame);
      }

      private static function text(param1:Number, param2:Number, param3:Number, param4:int, param5:uint, param6:Boolean = false, param7:String = "left") : TextField
      {
         var _loc8_:TextField = new TextField();
         _loc8_.selectable = false;
         _loc8_.mouseEnabled = false;
         _loc8_.x = param1;
         _loc8_.y = param2;
         _loc8_.width = param3;
         _loc8_.height = param4 + 9;
         _loc8_.defaultTextFormat = new TextFormat("Microsoft YaHei",param4,param5,param6,null,null,null,null,param7);
         return _loc8_;
      }

      private function createBanner() : void
      {
         var _loc1_:Shape = new Shape();
         var _loc2_:Matrix = new Matrix();
         var _loc3_:Shape = new Shape();
         var _loc4_:int = 0;
         var _loc5_:Number = 0;
         var _loc6_:Object = null;
         this._banner = new Sprite();
         this._banner.x = this._banner.y = 3;
         addChild(this._banner);
         _loc2_.createGradientBox(BANNER_WIDTH,BANNER_HEIGHT,Math.PI / 2,0,0);
         _loc1_.graphics.beginGradientFill(GradientType.LINEAR,[529209,1713486,3492189],[1,1,1],[0,150,255],_loc2_);
         _loc1_.graphics.drawRoundRect(0,0,BANNER_WIDTH,BANNER_HEIGHT,10,10);
         _loc1_.graphics.endFill();
         this._banner.addChild(_loc1_);
         _loc3_.graphics.beginFill(0);
         _loc3_.graphics.drawRoundRect(0,0,BANNER_WIDTH,BANNER_HEIGHT,10,10);
         _loc3_.graphics.endFill();
         this._banner.addChild(_loc3_);
         this._banner.mask = _loc3_;
         this._sigil = new Sprite();
         this._sigil.x = BANNER_WIDTH / 2;
         this._sigil.y = 66;
         this.drawSigil(this._sigil.graphics);
         this._banner.addChild(this._sigil);
         this._motes = new Shape();
         this._banner.addChild(this._motes);
         this._eyes = new Shape();
         this._banner.addChild(this._eyes);
         this._burst = new Shape();
         this._banner.addChild(this._burst);
         this._particles = [];
         while(_loc4_ < 18)
         {
            _loc5_ = Math.random();
            _loc6_ = {
               "x":Math.random() * BANNER_WIDTH,
               "y":Math.random() * BANNER_HEIGHT,
               "speed":0.25 + _loc5_ * 0.7,
               "size":1 + _loc5_ * 2.2,
               "phase":Math.random() * 6.28,
               "gold":_loc4_ % 3 != 0
            };
            this._particles.push(_loc6_);
            _loc4_++;
         }
         this._title = text(14,92,200,24,GOLD,true);
         this._title.text = "仙 人 模 式";
         this._title.filters = [new GlowFilter(15039520,0.9,8,8,2,2)];
         this._banner.addChild(this._title);
         this._levelName = text(16,118,220,12,PALE);
         this._banner.addChild(this._levelName);
         this._stateText = text(BANNER_WIDTH - 154,116,144,12,PALE,true,"right");
         this._banner.addChild(this._stateText);
      }

      private function drawSigil(param1:Graphics) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Number = 0;
         param1.lineStyle(1.5,GOLD,0.9);
         param1.drawCircle(0,0,62);
         param1.lineStyle(1,GOLD,0.7);
         param1.drawCircle(0,0,54);
         param1.lineStyle(1,GOLD,0.5);
         param1.drawCircle(0,0,30);
         while(_loc2_ < 9)
         {
            _loc3_ = _loc2_ * Math.PI * 2 / 9;
            param1.lineStyle(0,0,0);
            param1.beginFill(GOLD,0.95);
            param1.drawCircle(Math.cos(_loc3_) * 58,Math.sin(_loc3_) * 58,3.2);
            param1.endFill();
            param1.lineStyle(1,GOLD,0.55);
            param1.moveTo(Math.cos(_loc3_) * 30,Math.sin(_loc3_) * 30);
            param1.lineTo(Math.cos(_loc3_) * 54,Math.sin(_loc3_) * 54);
            _loc2_++;
         }
      }

      private function createLevelRow() : void
      {
         var _loc1_:TextField = text(12,147,50,12,GOLD,true);
         _loc1_.text = "精进";
         addChild(_loc1_);
         this._pips = new Shape();
         addChild(this._pips);
         this._levelText = text(296,147,114,12,16777215,true,"right");
         addChild(this._levelText);
         this._unlimited = text(262,147,70,11,GREEN,true);
         addChild(this._unlimited);
      }

      private function createEnergyBar() : void
      {
         this._energyBar = new Shape();
         addChild(this._energyBar);
         this._energyText = text(12,175,397,12,16777215,true,"center");
         this._energyText.filters = [new GlowFilter(0,0.8,3,3,3,2)];
         addChild(this._energyText);
      }

      private function createAttributes() : void
      {
         var _loc1_:int = 0;
         var _loc2_:TextField = null;
         var _loc3_:TextField = null;
         this._attributeBars = new Shape();
         addChild(this._attributeBars);
         this._attributeValues = [];
         while(_loc1_ < ATTRIBUTE_NAMES.length)
         {
            _loc2_ = text(12 + int(_loc1_ / 4) * 202,198 + _loc1_ % 4 * 15,40,11,GOLD);
            _loc2_.text = ATTRIBUTE_NAMES[_loc1_];
            addChild(_loc2_);
            _loc3_ = text(12 + int(_loc1_ / 4) * 202 + 128,198 + _loc1_ % 4 * 15,72,11,16777215,true,"right");
            addChild(_loc3_);
            this._attributeValues.push(_loc3_);
            _loc1_++;
         }
         this._hint = text(12,259,397,10,10142160);
         addChild(this._hint);
      }

      private function createButtons() : void
      {
         this._levelButton = new SageButton(128,32,14191135,function():void
         {
            SageProcessor.getInstance().request(SageProcessor.LEVEL_UP);
         });
         this._levelButton.x = 12;
         this._levelButton.y = 277;
         addChild(this._levelButton);
         this._absorbButton = new SageButton(128,32,4169567,function():void
         {
            SageProcessor.getInstance().request(SageProcessor.ABSORB);
         });
         this._absorbButton.x = 148;
         this._absorbButton.y = 277;
         addChild(this._absorbButton);
         this._toggleButton = new SageButton(125,32,15245852,function():void
         {
            SageProcessor.getInstance().request(SageProcessor.TOGGLE);
         });
         this._toggleButton.x = 284;
         this._toggleButton.y = 277;
         addChild(this._toggleButton);
      }

      private function createArts() : void
      {
         this._artHeader = text(12,314,260,12,GOLD,true);
         this._artHeader.text = "仙术  ·  职业忍术升级";
         addChild(this._artHeader);
         this._pageText = text(330,314,40,11,PALE,false,"center");
         addChild(this._pageText);
         this._previousButton = new SageButton(22,16,6845026,function():void
         {
            changePage(-1);
         });
         this._previousButton.x = 308;
         this._previousButton.y = 313;
         this._previousButton.setLabel("<");
         addChild(this._previousButton);
         this._nextButton = new SageButton(22,16,6845026,function():void
         {
            changePage(1);
         });
         this._nextButton.x = 372;
         this._nextButton.y = 313;
         this._nextButton.setLabel(">");
         addChild(this._nextButton);
         this._chips = new Sprite();
         addChild(this._chips);
      }

      private function changePage(param1:int) : void
      {
         this._page += param1;
         this.showArts();
      }

      public function showStatus(param1:Object) : void
      {
         var _loc2_:int = int(param1.level);
         var _loc3_:Boolean = Boolean(param1.active);
         this._status = param1;
         if((this._previousLevel >= 0 && _loc2_ > this._previousLevel) || (_loc3_ && !this._previousActive))
         {
            this._burstTime = 0.001;
         }
         this._previousLevel = _loc2_;
         this._previousActive = _loc3_;
         this._levelName.text = _loc2_ > 0 ? String(param1.levelName) : "尚未修行 · 以查克拉精华开启仙道";
         this._stateText.text = _loc3_ ? "◆ 仙人模式 · 发动中" : (_loc2_ > 0 ? "◇ 仙人模式 · 待机" : "◇ 未修行");
         this._stateText.textColor = _loc3_ ? 16765311 : PALE;
         this._levelText.text = _loc2_ > 0 ? "第 " + _loc2_ + " 层 · 精进 " + param1.refines + " 次" : "";
         this._unlimited.text = _loc2_ > 10 ? "∞ 无上限" : "";
         this.drawPips(_loc2_ > 0 ? int(param1.refines) % 10 : 0,_loc2_);
         this.drawEnergy();
         this.drawAttributes();
         this.updateButtons();
         this.showArts();
      }

      private static function format(param1:Number) : String
      {
         if(param1 >= 100000000)
         {
            return trim(param1 / 100000000) + "亿";
         }
         if(param1 >= 10000)
         {
            return trim(param1 / 10000) + "万";
         }
         return String(int(param1));
      }

      private static function trim(param1:Number) : String
      {
         var _loc2_:String = param1.toFixed(param1 >= 100 ? 0 : 1);
         if(_loc2_.length > 2 && _loc2_.substr(_loc2_.length - 2) == ".0")
         {
            _loc2_ = _loc2_.substr(0,_loc2_.length - 2);
         }
         return _loc2_;
      }

      private function drawPips(param1:int, param7:int) : void
      {
         var _loc2_:Graphics = this._pips.graphics;
         var _loc3_:int = 0;
         var _loc4_:Number = 0;
         var _loc5_:Number = 0;
         var _loc6_:Boolean = false;
         _loc2_.clear();
         while(_loc3_ < 10)
         {
            _loc4_ = 56 + _loc3_ * 20;
            _loc5_ = 154;
            _loc6_ = _loc3_ < param1;
            _loc2_.lineStyle(1,_loc6_ ? 16771755 : 5992820,_loc6_ ? 1 : 0.8);
            _loc2_.beginFill(_loc6_ ? (param7 > 10 ? 16764006 : 16757790) : 1713486,_loc6_ ? 1 : 0.9);
            _loc2_.moveTo(_loc4_,_loc5_ - 7);
            _loc2_.lineTo(_loc4_ + 7,_loc5_);
            _loc2_.lineTo(_loc4_,_loc5_ + 7);
            _loc2_.lineTo(_loc4_ - 7,_loc5_);
            _loc2_.lineTo(_loc4_,_loc5_ - 7);
            _loc2_.endFill();
            _loc3_++;
         }
         this._pips.filters = param7 > 0 ? [new GlowFilter(15039520,param7 > 10 ? 0.9 : 0.5,6,6,2,2)] : [];
      }

      private function drawEnergy() : void
      {
         var _loc1_:Graphics = this._energyBar.graphics;
         var _loc2_:Number = int(this._status.energyCap) > 0 ? Number(this._status.energy) / Number(this._status.energyCap) : 0;
         var _loc3_:Matrix = new Matrix();
         _loc2_ = Math.max(0,Math.min(1,_loc2_));
         _loc1_.clear();
         _loc1_.lineStyle(1,5992820,0.9);
         _loc1_.beginFill(530460,1);
         _loc1_.drawRoundRect(12,172,397,19,10,10);
         _loc1_.endFill();
         if(_loc2_ > 0)
         {
            _loc3_.createGradientBox(397,19,Math.PI / 2,12,172);
            _loc1_.lineStyle();
            _loc1_.beginGradientFill(GradientType.LINEAR,[14024576,6671709,2987846],[1,1,1],[0,120,255],_loc3_);
            _loc1_.drawRoundRect(13,173,Math.max(14,395 * _loc2_),17,9,9);
            _loc1_.endFill();
         }
         this._energyText.text = "自然能量   " + this._status.energy + " / " + this._status.energyCap;
      }

      private function drawAttributes() : void
      {
         var _loc1_:Graphics = this._attributeBars.graphics;
         var _loc2_:Array = this._status.bonus;
         var _loc3_:Number = 1;
         var _loc4_:int = 0;
         var _loc5_:Number = 0;
         var _loc6_:Number = 0;
         for each(_loc5_ in _loc2_)
         {
            _loc3_ = Math.max(_loc3_,_loc5_);
         }
         _loc1_.clear();
         while(_loc4_ < _loc2_.length)
         {
            _loc5_ = 12 + int(_loc4_ / 4) * 202 + 40;
            _loc6_ = 198 + _loc4_ % 4 * 15 + 5;
            _loc1_.beginFill(1713486,1);
            _loc1_.drawRoundRect(_loc5_,_loc6_,86,6,6,6);
            _loc1_.endFill();
            if(_loc2_[_loc4_] > 0)
            {
               _loc1_.beginFill(_loc4_ % 2 == 0 ? 16757790 : 10412381,1);
               _loc1_.drawRoundRect(_loc5_,_loc6_,Math.max(4,86 * _loc2_[_loc4_] / _loc3_),6,6,6);
               _loc1_.endFill();
            }
            TextField(this._attributeValues[_loc4_]).text = _loc2_[_loc4_] > 0 ? "+" + format(_loc2_[_loc4_]) : "--";
            _loc4_++;
         }
         this._hint.text = int(this._status.level) > 0 ? "开启即须佐之男二阶段；每精进一次(10万精华)+100攻防闪+1暴击，无上限；每6秒耗1点能量；仙术×" + (Number(this._status.multiplier) / 100).toFixed(2) : "开启后发动仙人模式获得上方属性，可不断精进；职业忍术可升级为仙术";
      }

      private function updateButtons() : void
      {
         var _loc1_:int = int(this._status.level);
         var _loc2_:Boolean = Boolean(this._status.active);
         this._levelButton.setLabel(_loc1_ > 0 ? "精进仙人模式" : "开启仙人模式",format(this._status.nextCost) + " 查克拉精华");
         this._absorbButton.setLabel("吸收自然能量","+" + this._status.absorbGain + "  /  " + format(this._status.absorbCost) + " 精华");
         this._absorbButton.setUsable(_loc1_ > 0 && int(this._status.energy) < int(this._status.energyCap));
         this._toggleButton.setLabel(_loc2_ ? "解除仙人模式" : "进入仙人模式");
         this._toggleButton.setAccent(_loc2_ ? 11880749 : 15245852);
         this._toggleButton.setUsable(_loc2_ || (_loc1_ > 0 && int(this._status.energy) >= 10));
      }

      private function showArts() : void
      {
         var _loc1_:Array = this._status == null ? [] : this._status.arts;
         var _loc2_:int = Math.max(1,Math.ceil(_loc1_.length / CHIPS_PER_PAGE));
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         while(this._chips.numChildren > 0)
         {
            this._chips.removeChildAt(0);
         }
         this._page = Math.max(0,Math.min(_loc2_ - 1,this._page));
         this._pageText.text = (this._page + 1) + " / " + _loc2_;
         this._previousButton.setUsable(this._page > 0);
         this._nextButton.setUsable(this._page < _loc2_ - 1);
         if(_loc1_.length == 0)
         {
            this._artHeader.text = "仙术  ·  尚未学会职业忍术";
            return;
         }
         this._artHeader.text = "仙术  ·  职业忍术升级";
         _loc3_ = this._page * CHIPS_PER_PAGE;
         while(_loc3_ < _loc1_.length && _loc4_ < CHIPS_PER_PAGE)
         {
            this.addChip(_loc1_[_loc3_],12 + _loc4_ * 102);
            _loc3_++;
            _loc4_++;
         }
      }

      private function addChip(param1:Object, param2:Number) : void
      {
         var _loc3_:Sprite = new Sprite();
         var _loc4_:Boolean = Boolean(param1.upgraded);
         var _loc5_:Matrix = new Matrix();
         var _loc6_:TextField = text(0,3,96,12,_loc4_ ? 3150608 : 14211288,true,"center");
         var _loc7_:TextField = text(0,18,96,10,_loc4_ ? 8601600 : 10142160,false,"center");
         var _loc8_:int = int(param1.id);
         _loc5_.createGradientBox(96,34,Math.PI / 2,0,0);
         _loc3_.graphics.lineStyle(1,_loc4_ ? 16771755 : 5992820,1);
         _loc3_.graphics.beginGradientFill(GradientType.LINEAR,_loc4_ ? [16772221,16764006,14191135] : [2764862,1713486],_loc4_ ? [1,1,1] : [1,1],_loc4_ ? [0,120,255] : [0,255],_loc5_);
         _loc3_.graphics.drawRoundRect(0,0,96,34,8,8);
         _loc3_.graphics.endFill();
         _loc6_.text = String(param1.name);
         _loc7_.text = _loc4_ ? "仙术 · 已觉醒" : "升级  " + format(this._status.artCost);
         _loc3_.addChild(_loc6_);
         _loc3_.addChild(_loc7_);
         _loc3_.x = param2;
         _loc3_.y = 330;
         _loc3_.mouseChildren = false;
         if(_loc4_)
         {
            _loc3_.filters = [new GlowFilter(15039520,0.7,8,8,2,2)];
         }
         else
         {
            _loc3_.buttonMode = true;
            _loc3_.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
            {
               SageProcessor.getInstance().request(SageProcessor.ART,_loc8_);
            });
            _loc3_.addEventListener(MouseEvent.ROLL_OVER,function(param1:MouseEvent):void
            {
               _loc3_.filters = [new GlowFilter(GREEN,0.8,8,8,2,2)];
            });
            _loc3_.addEventListener(MouseEvent.ROLL_OUT,function(param1:MouseEvent):void
            {
               _loc3_.filters = [];
            });
         }
         this._chips.addChild(_loc3_);
      }

      private function onFrame(param1:Event) : void
      {
         var _loc2_:Boolean = this._status != null && Boolean(this._status.active);
         this._glow += ((_loc2_ ? 1 : 0) - this._glow) * 0.07;
         this._sigil.rotation += 0.15 + this._glow * 0.6;
         this._sigil.alpha = 0.16 + this._glow * 0.34;
         this.drawEyes();
         this.drawMotes();
         this.drawBurst();
      }

      private function drawEyes() : void
      {
         var _loc1_:Graphics = this._eyes.graphics;
         var _loc2_:Number = 0.26 + this._glow * 0.74;
         var _loc3_:Number = 1 + Math.sin(new Date().time / 700) * 0.04 * this._glow;
         _loc1_.clear();
         this.drawEye(_loc1_,BANNER_WIDTH / 2 - 80,60,-1,_loc2_ * _loc3_);
         this.drawEye(_loc1_,BANNER_WIDTH / 2 + 80,60,1,_loc2_ * _loc3_);
         this._eyes.filters = [new GlowFilter(16757790,0.25 + this._glow * 0.55,10 + this._glow * 8,10 + this._glow * 8,2,2)];
      }

      private function drawEye(param1:Graphics, param2:Number, param3:Number, param4:int, param5:Number) : void
      {
         var _loc6_:Number = 0.3 + this._glow * 0.7;
         var _loc7_:Matrix = new Matrix();
         var _loc8_:Number = 26 * param5 + 1;
         var _loc9_:Number = Math.min(14,_loc8_ * 0.8);
         _loc7_.createGradientBox(170,64,0,param2 - 85 + param4 * 22,param3 - 32);
         param1.beginGradientFill(GradientType.RADIAL,[16741931,13778970,13778970],[0.85 * _loc6_,0.5 * _loc6_,0],[0,140,255],_loc7_);
         param1.drawEllipse(param2 - 85 + param4 * 22,param3 - 32,170,64);
         param1.endFill();
         param1.beginFill(14831644,0.78 * _loc6_);
         param1.moveTo(param2 + param4 * 28,param3 - 9);
         param1.curveTo(param2 + param4 * 72,param3 - 34,param2 + param4 * 116,param3 - 24);
         param1.curveTo(param2 + param4 * 80,param3 - 4,param2 + param4 * 34,param3 + 7);
         param1.endFill();
         param1.lineStyle(2,16751164,0.65 * _loc6_);
         param1.moveTo(param2 + param4 * 12,param3 + 8 + 16 * param5);
         param1.curveTo(param2 + param4 * 46,param3 + 30,param2 + param4 * 76,param3 + 22);
         param1.lineStyle();
         param1.beginFill(16774351,0.97);
         param1.moveTo(param2 - 38,param3);
         param1.curveTo(param2,param3 - _loc8_ * 2,param2 + 38,param3);
         param1.curveTo(param2,param3 + _loc8_ * 1.7,param2 - 38,param3);
         param1.endFill();
         _loc7_ = new Matrix();
         _loc7_.createGradientBox(_loc9_ * 2,_loc9_ * 2,0,param2 - _loc9_,param3 - _loc9_);
         param1.beginGradientFill(GradientType.RADIAL,[16773242,15905822,11955722],[1,1,1],[0,150,255],_loc7_);
         param1.drawCircle(param2,param3,_loc9_);
         param1.endFill();
         param1.beginFill(2102533,1);
         param1.drawRoundRect(param2 - _loc9_ * 0.82,param3 - _loc9_ * 0.2,_loc9_ * 1.64,_loc9_ * 0.4,_loc9_ * 0.4,_loc9_ * 0.4);
         param1.endFill();
         param1.beginFill(16777215,0.85);
         param1.drawCircle(param2 - _loc9_ * 0.35,param3 - _loc9_ * 0.4,_loc9_ * 0.17);
         param1.endFill();
         param1.lineStyle(2.4,4136208,1);
         param1.moveTo(param2 - 38,param3);
         param1.curveTo(param2,param3 - _loc8_ * 2,param2 + 38,param3);
         param1.lineStyle(1.2,4136208,0.8);
         param1.curveTo(param2,param3 + _loc8_ * 1.7,param2 - 38,param3);
         param1.lineStyle();
      }

      private function drawMotes() : void
      {
         var _loc1_:Graphics = this._motes.graphics;
         var _loc2_:Object = null;
         var _loc3_:Number = 0.15 + this._glow * 0.85;
         _loc1_.clear();
         for each(_loc2_ in this._particles)
         {
            _loc2_.y -= _loc2_.speed * (0.5 + this._glow);
            _loc2_.phase += 0.05;
            if(_loc2_.y < -4)
            {
               _loc2_.y = BANNER_HEIGHT + 4;
               _loc2_.x = Math.random() * BANNER_WIDTH;
            }
            _loc1_.beginFill(_loc2_.gold ? 16772736 : 10412381,_loc3_ * (0.35 + 0.35 * Math.sin(_loc2_.phase)));
            _loc1_.drawCircle(_loc2_.x + Math.sin(_loc2_.phase * 0.7) * 6,_loc2_.y,_loc2_.size);
            _loc1_.endFill();
         }
      }

      private function drawBurst() : void
      {
         var _loc1_:Graphics = this._burst.graphics;
         _loc1_.clear();
         if(this._burstTime <= 0)
         {
            return;
         }
         _loc1_.lineStyle(3 * (1 - this._burstTime) + 1,16772736,1 - this._burstTime);
         _loc1_.drawCircle(BANNER_WIDTH / 2,66,20 + this._burstTime * 230);
         _loc1_.lineStyle(1.5,16777215,(1 - this._burstTime) * 0.7);
         _loc1_.drawCircle(BANNER_WIDTH / 2,66,10 + this._burstTime * 170);
         this._burstTime += 0.028;
         if(this._burstTime >= 1)
         {
            this._burstTime = 0;
         }
      }
   }
}
