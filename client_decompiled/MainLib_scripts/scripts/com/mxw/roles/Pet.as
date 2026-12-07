package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.pet.PetSpawnInfo;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.avatar.RoleNamePane;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.roles.samplers.Sampler;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.controls.pet.PetManager;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import gs.TweenLite;
   
   public class Pet extends AbstractLifeObject
   {
      
      public static const TIME_ATTRI_CHANGE_TIP:int = 200;
      
      protected var _sampler:Sampler = null;
      
      public var curSkillID:int = 101;
      
      public var isAttack:Boolean = false;
      
      private var _aryAttriChangeTips:Array;
      
      public var isAttackPet:Boolean;
      
      public var petSpawnInfo:PetSpawnInfo;
      
      protected var _namePane:RoleNamePane = null;
      
      private var timeLeftAttriChangeTip:int = 0;
      
      private var _name:String;
      
      public function Pet()
      {
         super();
         this.mouseEnabled = false;
         animation.mouseEnabled = false;
      }
      
      override protected function createAnimation() : void
      {
         animation = new PetSprite(this);
         addChild(animation);
      }
      
      override public function set isDarkSight(param1:Boolean) : void
      {
         super.isDarkSight = true;
         if(this.isPetMine())
         {
            if(param1)
            {
               animation.alpha = 0.5;
            }
            else
            {
               animation.alpha = 1;
            }
         }
         else
         {
            this.visible = !param1;
         }
      }
      
      public function get petSprite() : PetSprite
      {
         return animation as PetSprite;
      }
      
      private function onFinishTipDownTween(param1:Sprite) : void
      {
         removeChild(param1);
         param1 = null;
      }
      
      public function isPetMine() : Boolean
      {
         return this.petSpawnInfo.charId == API.dataCenter.playerId;
      }
      
      override public function set movementAction(param1:int) : void
      {
         if(this.isAttack)
         {
            return;
         }
         if(ActionPet.isSkillAct(param1))
         {
            this.isAttack = true;
         }
         else
         {
            this.isAttack = false;
         }
         setMovementAction(param1,true,true);
      }
      
      override public function showMouseOverEffect(param1:Boolean) : void
      {
         var _loc2_:Character = null;
         super.showMouseOverEffect(param1);
         if(param1)
         {
            _loc2_ = API.characterHandler.getCharacter(this.petSpawnInfo.charId);
            if(_loc2_)
            {
               this.setName(this._name + "(" + _loc2_.characterName + CNCore.PET_00001 + ")[" + (this.isAttackPet ? CNCore.PET_STATUS_FIGHT + "]" : CNCore.PET_STATUS_FUSHEN + "]"));
            }
         }
         else
         {
            this.setName(this._name + "[" + (this.isAttackPet ? CNCore.PET_STATUS_FIGHT + "]" : CNCore.PET_STATUS_FUSHEN + "]"));
         }
      }
      
      override public function get headPoint() : Point
      {
         return (animation as PetSprite).headPoint;
      }
      
      public function set sampler(param1:Sampler) : void
      {
         if(param1)
         {
            this._sampler = param1;
            this._sampler.character = this;
         }
      }
      
      public function setName(param1:String) : void
      {
         this._namePane.text = param1;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Number = Number(NaN);
         var _loc3_:Number = Number(NaN);
         if(API.world.maploading && this.petSpawnInfo.charId == API.dataCenter.playerId || pause)
         {
            return;
         }
         if(this._sampler)
         {
            _loc2_ = _velocity.x;
            _loc3_ = _velocity.y;
         }
         var _loc4_:Boolean = DisplayUtil.outOfStage(this,false);
         if(_loc4_)
         {
            if(inLayerNow)
            {
               ALayerManager.getInstance().removeChild(this);
            }
         }
         if(this.isAttack && this.petSprite.actionEnd())
         {
            this.isAttack = false;
            this.movementAction = ActionPet.stand0;
         }
         var _loc5_:Boolean = (movementAction == ActionPet.stand0 || movementAction == ActionPet.stand1) && currFoothold != null;
         oldFoothold = currFoothold;
         oldVelocity = _velocity.clone();
         if(_controller)
         {
            _controller.tick(param1);
         }
         if(!_loc5_)
         {
            applyGravity(param1);
         }
         if(!_loc5_)
         {
            checkCollision(param1);
         }
         if(currFoothold)
         {
            floor = currFoothold.floor;
         }
         if(_controller)
         {
            _controller.tickEnd(param1);
         }
         if(this._sampler)
         {
            if(_velocity.x == _loc2_ && _velocity.y == _loc3_)
            {
               noinvalidate(Invalidation.VELOCITY);
            }
            this._sampler.tick(param1);
         }
         if(!this.isAttack)
         {
            if(!_loc5_)
            {
               applyVelocity(param1);
            }
         }
         if(!_loc5_)
         {
            checkAbyss(param1);
         }
         if(!(!this.isPetMine() && (_loc4_ || !animation.visible)))
         {
            this.tickAnimation(param1);
         }
         var _loc6_:Boolean = true;
         if(_loc4_)
         {
            _loc6_ = false;
         }
         else if(currFoothold == oldFoothold && inLayerNow)
         {
            _loc6_ = false;
         }
         if(_loc6_)
         {
            tikcLayer(param1);
         }
         if(this.timeLeftAttriChangeTip > 0)
         {
            this.timeLeftAttriChangeTip -= param1;
         }
         if(this.timeLeftAttriChangeTip <= 0 && this._aryAttriChangeTips && this._aryAttriChangeTips.length > 0)
         {
            this.showFristAttriChangeTip();
            this.timeLeftAttriChangeTip = TIME_ATTRI_CHANGE_TIP;
         }
         if(this.visible)
         {
            if(this.isHidePet())
            {
               this.visible = false;
            }
         }
         else if(!this.visible && !this.isDarkSight)
         {
            if(!this.isHidePet())
            {
               this.visible = true;
            }
         }
      }
      
      public function setAnimationShow(param1:Boolean) : void
      {
         if(!this.isPetMine())
         {
            animation.visible = param1;
         }
      }
      
      override protected function movementAction2Action(param1:int) : int
      {
         return param1;
      }
      
      override public function tickAnimation(param1:int) : void
      {
         if(pause)
         {
            return;
         }
         super.tickAnimation(param1);
      }
      
      public function showName(param1:String) : void
      {
         var _loc3_:int = 0;
         this._name = param1;
         if(this._namePane)
         {
            if(this._namePane.parent)
            {
               this._namePane.parent.removeChild(this._namePane);
            }
            this._namePane = null;
         }
         var _loc2_:Boolean = PetManager.getInstance().isWeiShouPet(this.petSpawnInfo.itemid);
         if(!this._namePane)
         {
            _loc3_ = 16777215;
            if(param1.indexOf(PetAptitude.ApitudeNames[PetAptitude.WEISHOU]) != -1)
            {
               _loc3_ = int(PetAptitude.getApitudeColor(PetAptitude.WEISHOU,_loc2_));
            }
            else if(param1.indexOf(PetAptitude.ApitudeNames[PetAptitude.CRACKAJACK]) != -1)
            {
               _loc3_ = int(PetAptitude.getApitudeColor(PetAptitude.CRACKAJACK,_loc2_));
            }
            else if(param1.indexOf(PetAptitude.ApitudeNames[PetAptitude.EXCELLENCE]) != -1)
            {
               _loc3_ = int(PetAptitude.getApitudeColor(PetAptitude.EXCELLENCE,_loc2_));
            }
            else if(param1.indexOf(PetAptitude.ApitudeNames[PetAptitude.NORMAL]) != -1)
            {
               _loc3_ = int(PetAptitude.getApitudeColor(PetAptitude.NORMAL,_loc2_));
            }
            else if(param1.indexOf(PetAptitude.ApitudeNames[PetAptitude.PREEMINENCE]) != -1)
            {
               _loc3_ = int(PetAptitude.getApitudeColor(PetAptitude.PREEMINENCE,_loc2_));
            }
            this._namePane = new RoleNamePane(_loc3_);
            addChild(this._namePane);
         }
         if(_loc2_)
         {
            param1 = this.getWeiShouRealName(param1);
            this._name = param1;
         }
         this._namePane.text = param1 + "[" + (this.isAttackPet ? CNCore.PET_STATUS_FIGHT + "]" : CNCore.PET_STATUS_FUSHEN + "]");
         this._namePane.y = this._namePane.paneHeight - 3;
      }
      
      private function getWeiShouRealName(param1:String) : String
      {
         var _loc2_:String = param1;
         var _loc3_:RegExp = /\(\W{1,}\)/;
         return _loc2_.replace(_loc3_,"");
      }
      
      public function setNameShow(param1:Boolean) : void
      {
         if(!this.isPetMine())
         {
            this._namePane.visible = param1;
         }
      }
      
      override public function get outerBodyRect() : Rectangle
      {
         var _loc1_:Rectangle = new Rectangle(-27,-95,54,95);
         var _loc2_:Rectangle = new Rectangle();
         GeomUtil.copyRectangle(_loc2_,_loc1_,direction == Direction.RIGHT);
         _loc2_.offset(x,y);
         return _loc2_;
      }
      
      override protected function onMouseOut(param1:MouseEvent) : void
      {
         super.onMouseOut(param1);
      }
      
      private function showFristAttriChangeTip() : void
      {
         var _loc1_:Object = null;
         var _loc2_:TextField = null;
         var _loc3_:TextFormat = null;
         var _loc4_:Sprite = null;
         if(this._aryAttriChangeTips.length > 0)
         {
            _loc1_ = this._aryAttriChangeTips.shift();
            _loc2_ = new TextField();
            _loc2_.selectable = _loc2_.mouseEnabled = false;
            _loc2_.autoSize = TextFieldAutoSize.LEFT;
            _loc3_ = new TextFormat();
            if(_loc1_["num"] >= 500)
            {
               _loc3_.size = 22;
            }
            else if(_loc1_["num"] >= 100)
            {
               _loc3_.size = 20;
            }
            else
            {
               _loc3_.size = 18;
            }
            _loc3_.bold = true;
            _loc3_.color = _loc1_.color;
            _loc2_.defaultTextFormat = _loc3_;
            _loc2_.setTextFormat(_loc3_);
            if(_loc1_.num != 0)
            {
               _loc2_.text = _loc1_.tip + "  " + (_loc1_.add ? "+" : "-") + " " + _loc1_.num;
            }
            else
            {
               _loc2_.text = _loc1_.tip;
            }
            if(_loc1_.num == 0 && _loc1_.tip == "")
            {
               _loc2_.text = CNCore.FIGHT_MISS;
            }
            _loc2_.filters = [new GlowFilter(0,0.6)];
            _loc4_ = new Sprite();
            _loc4_.addChild(_loc2_);
            _loc2_.x = -_loc2_.textWidth / 2;
            _loc2_.y = -_loc2_.textHeight / 2;
            addChild(_loc4_);
            _loc4_.y = -this.outerBodyRect.height + 12;
            _loc4_.alpha = 0.2;
            if(_loc1_.num == 0 && _loc1_.tip == "")
            {
               TweenLite.to(_loc4_,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
                  "x":160,
                  "alpha":1,
                  "onComplete":this.onFinishTipLeftTween,
                  "onCompleteParams":[_loc4_]
               });
            }
            else
            {
               TweenLite.to(_loc4_,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
                  "y":-this.outerBodyRect.height - 80 + 12,
                  "alpha":1,
                  "onComplete":this.onFinishTipUpTween,
                  "onCompleteParams":[_loc4_]
               });
            }
         }
      }
      
      public function speakWords(param1:String) : void
      {
      }
      
      private function isHidePet() : Boolean
      {
         if(Boolean(API.map.nowInMuVsXiao) || MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
         {
            return true;
         }
         return false;
      }
      
      private function onFinishTipLeftTween(param1:Sprite) : void
      {
         TweenLite.to(param1,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
            "x":30,
            "alpha":0.2,
            "onComplete":this.onFinishTipDownTween,
            "onCompleteParams":[param1]
         });
      }
      
      public function player_addAttriChangeTip(param1:String, param2:int, param3:Boolean, param4:int = 0, param5:uint = 16776960) : void
      {
         switch(param4)
         {
            case CocoStatType.ZQ:
               param5 = 39423;
               break;
            case CocoStatType.HP:
            case CocoStatType.MAXHP:
               param5 = 16737792;
               break;
            case CocoStatType.MP:
            case CocoStatType.MAXMP:
               param5 = 6737151;
               break;
            case CocoStatType.CHAR_HP_COMMON:
            case CocoStatType.CHAR_HP_BSK:
            case CocoStatType.MOB_HP_BSK:
               param5 = 16711680;
               break;
            case CocoStatType.MOB_HP_COMMON:
               param5 = 16777215;
               break;
            case CocoStatType.SKILL:
               param5 = 3316223;
               break;
            default:
               param5 = 16776960;
         }
         if(param2 == 0 && param1 == "")
         {
            param5 = 255;
         }
         if(this._aryAttriChangeTips == null)
         {
            this._aryAttriChangeTips = new Array();
         }
         this._aryAttriChangeTips.push({
            "tip":param1,
            "num":param2,
            "add":param3,
            "color":param5
         });
         while(this._aryAttriChangeTips.length > 50)
         {
            this._aryAttriChangeTips.shift();
         }
      }
      
      private function onFinishTipUpTween(param1:Sprite) : void
      {
         TweenLite.to(param1,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
            "y":-this.outerBodyRect.height - 30 + 12,
            "alpha":0.2,
            "onComplete":this.onFinishTipDownTween,
            "onCompleteParams":[param1]
         });
      }
   }
}

