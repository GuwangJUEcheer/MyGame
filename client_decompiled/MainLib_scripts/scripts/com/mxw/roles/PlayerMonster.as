package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.MobSkillItem;
   import com.mxw.data.PlayerMonsterSpawnInfo;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.EquippedInfo;
   import com.mxw.data.skill.MobForcedSkillInfo;
   import com.mxw.roles.aura.AuraLayerItem;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.controllers.MobCommandController;
   import com.mxw.roles.controllers.mob.MobControllerFactory;
   import com.mxw.roles.data.MobInfo;
   import com.mxw.roles.enums.Action;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class PlayerMonster extends Monster
   {
      
      private var _bodyRect:Rectangle;
      
      private var _oid:Number = 0;
      
      private var _playerShenqiEffect:AuraLayerItem;
      
      public function PlayerMonster(param1:PlayerMonsterSpawnInfo)
      {
         super(new MPlayerMonsterSpawnInfo(param1));
         forcedSkills = this.convert2ForcedSkills(param1.skills);
      }
      
      override public function get mobBmdHeight() : Number
      {
         return this.charAnimation.charHeight + 3;
      }
      
      override public function get objectId() : Number
      {
         return this._oid;
      }
      
      override public function tick(param1:int) : void
      {
         pastTime += param1;
         if(pastTime < tickDelay)
         {
            return;
         }
         if(Boolean(API.world.maploading) && inControl)
         {
            return;
         }
         _positionChange = false;
         var _loc2_:Boolean = false;
         if(DisplayUtil.outOfStage(this,false))
         {
            _loc2_ = true;
         }
         if(_loc2_)
         {
            if(API.targetHandler.curTarget == this)
            {
               API.targetHandler.curTarget = null;
            }
            if(API.targetHandler.viewTarget == this)
            {
               API.targetHandler.viewTarget = null;
            }
            if(API.targetHandler.mouseOverTarget == this)
            {
               API.targetHandler.mouseOverTarget = null;
            }
            if(inLayerNow)
            {
               ALayerManager.getInstance().removeChild(this);
            }
         }
         if(speakPane)
         {
            speakPane.x = x;
            speakPane.y = y - this.mobBmdHeight - 2;
         }
         var _loc3_:Boolean = movementAction != Action.walk && movementAction != Action.jump && currFoothold != null;
         if(isHitAway)
         {
            _loc3_ = false;
         }
         oldFoothold = currFoothold;
         if(currFoothold)
         {
            floor = currFoothold.floor;
         }
         oldVelocity = _velocity.clone();
         if(_controller)
         {
            _controller.tick(param1);
         }
         if(pathHandler)
         {
            pathHandler.tick(param1);
         }
         if(Boolean(_sampler) && inControl)
         {
            _sampler.tick(param1);
         }
         if(!_loc3_)
         {
            applyGravity(param1);
         }
         if(!_loc3_)
         {
            checkCollision(param1);
         }
         if(inControl && Boolean(_controller))
         {
            _controller.tickEnd(param1);
         }
         if(!_loc3_)
         {
            applyVelocity(param1);
         }
         if(!_loc3_)
         {
            checkAbyss(param1);
         }
         if(!(Boolean(API.world.maploading) || _loc2_ && !isDie && !isAttack))
         {
            tickAnimation(param1);
         }
         if(bianyiOrBossEffect)
         {
            bianyiOrBossEffect.visible = !_loc2_ && !isDie;
            if(bianyiOrBossEffect.visible)
            {
               bianyiOrBossEffect.x = this.x;
               bianyiOrBossEffect.y = this.y;
               bianyiOrBossEffect.tick(param1);
            }
         }
         if(this._playerShenqiEffect)
         {
            this.layerPlayerShenqiEffect();
            this._playerShenqiEffect.visible = !_loc2_ && !isDie;
            if(this._playerShenqiEffect.visible)
            {
               this._playerShenqiEffect.x = this.x;
               this._playerShenqiEffect.y = this.y;
               this._playerShenqiEffect.tick(param1);
            }
         }
         var _loc4_:Boolean = true;
         if(_loc2_)
         {
            _loc4_ = false;
         }
         else if(currFoothold == oldFoothold && inLayerNow)
         {
            _loc4_ = false;
         }
         if(_loc4_)
         {
            tikcLayer(param1);
         }
         if(timeLeftAttriChangeTip > 0)
         {
            timeLeftAttriChangeTip -= param1;
         }
         if(timeLeftAttriChangeTip <= 0 && Boolean(_aryAttriChangeTips) && _aryAttriChangeTips.length > 0)
         {
            showFristAttriChangeTip();
            timeLeftAttriChangeTip = TIME_ATTRI_CHANGE_TIP;
         }
      }
      
      private function _onLoadMobData() : void
      {
         _mobInfo = new MobInfo();
         _mobInfo.level = this.playerSpawnInfo.charLevel;
         _mobInfo.speed = this.playerSpawnInfo.wlkSpeed;
         _mobInfo.area = 8;
         _mobInfo.areaChase = 50;
         _mobInfo.commonAttack = Action.ActionName[Action.stab1];
         _mobInfo.firstAttack = 1;
         _mobInfo.ai = 0;
         if(_monsterSpawnInfo.firstAttack >= 0)
         {
            _mobInfo.firstAttack = _monsterSpawnInfo.firstAttack;
         }
         _isPetMonster = false;
         var _loc1_:String = true ? "Effect_BossGuanHuan" : "Effect_BianYiGuanHuan";
         bianyiOrBossEffect = new AuraLayerItem(_loc1_);
         bianyiOrBossEffect.autoTick = false;
         bianyiOrBossEffect.fps = 40;
         if(1 == 1)
         {
            bianyiOrBossEffect.scaleX = 168 / 76;
            bianyiOrBossEffect.scaleY = 40 / 76;
         }
         else
         {
            bianyiOrBossEffect.scaleX = 118 / 126;
            bianyiOrBossEffect.scaleY = 28 / 126;
         }
         bianyiOrBossEffect.mouseEnabled = bianyiOrBossEffect.mouseChildren = false;
         addJingyingIcons();
         _mobNamePane = getMobNameStrShow();
         addChild(_mobNamePane);
         _mobNamePane.y = 2 + _mobNamePane.paneHeight;
         _hasJumpAction = true;
         _hasFlyAction = false;
         _hasMove = true;
         _hasStandAction = true;
         _hasSkillActions = true;
         _hasAttackActions = true;
         _hasDieAction = true;
         _hasChaseAction = true;
         var _loc2_:int = int(_monsterSpawnInfo["wlkSpeed"]);
         this.walkSpeedFactor = 1.4 * _loc2_ / 100;
         this.movementAction = Action.stand;
         if(_monsterSpawnInfo.firstAttack >= 0)
         {
            mobInfo.firstAttack = _monsterSpawnInfo.firstAttack;
         }
         this.x = _monsterSpawnInfo.position.x;
         this.y = _monsterSpawnInfo.position.y;
         if(inControl && (controller == null || controller is MobCommandController))
         {
            controller = MobControllerFactory.getController(mobInfo.ai,this);
         }
         this.applyVisiblePlayerLook();
         this.createPlayerShenqiEffect();
      }
      
      private function applyVisiblePlayerLook() : void
      {
         var _loc1_:EquippedInfo = null;
         var _loc2_:String = null;
         this.charAnimation.clearEquip();
         this.charAnimation.skin = this.playerSpawnInfo.id;
         this.charAnimation.face = this.playerSpawnInfo.face;
         this.charAnimation.lingQiFace = this.playerSpawnInfo.lingFace;
         this.charAnimation.lingQiColor = this.playerSpawnInfo.lingColor;
         for each(_loc1_ in this.playerSpawnInfo.equippedLook)
         {
            _loc2_ = EquipmentPosition.getAttriNameFromPos(_loc1_.position);
            if((this.charAnimation as Object).hasOwnProperty(_loc2_))
            {
               this.charAnimation[_loc2_] = _loc1_.itemId;
            }
         }
      }
      
      private function createPlayerShenqiEffect() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:String = null;
         for each(_loc2_ in this.playerSpawnInfo.shenqiIds)
         {
            _loc1_ = Math.max(_loc1_,_loc2_);
         }
         if(_loc1_ <= 0)
         {
            return;
         }
         _loc3_ = StringTool.getShenQiAuraEffectName(_loc1_);
         if(!_loc3_)
         {
            return;
         }
         this._playerShenqiEffect = new AuraLayerItem(_loc3_);
         this._playerShenqiEffect.autoTick = false;
         this._playerShenqiEffect.fps = 40;
         this._playerShenqiEffect.mouseEnabled = false;
         this._playerShenqiEffect.mouseChildren = false;
         if(_loc3_ == "Effect_BossGuanHuan")
         {
            this._playerShenqiEffect.alpha = 0.7;
            this._playerShenqiEffect.scaleX = -168 / 76;
            this._playerShenqiEffect.scaleY = 40 / 76;
         }
         else
         {
            this._playerShenqiEffect.scaleX = -224 / 180;
            this._playerShenqiEffect.scaleY = 95 / 181.6;
         }
         this.layerPlayerShenqiEffect();
      }
      
      private function layerPlayerShenqiEffect() : void
      {
         if(!this._playerShenqiEffect || this._playerShenqiEffect.inLayerNow)
         {
            return;
         }
         if(currFoothold)
         {
            ALayerManager.getInstance().getALayer(currFoothold.index1).addChild(this._playerShenqiEffect);
         }
         else if(oldFoothold == null && _foothodY == int.MIN_VALUE)
         {
            ALayerManager.getInstance().getALayer(7).addChild(this._playerShenqiEffect);
         }
      }
      
      override public function removeAll() : void
      {
         super.removeAll();
         if(this._playerShenqiEffect && this._playerShenqiEffect.inLayerNow)
         {
            ALayerManager.getInstance().removeChild(this._playerShenqiEffect);
         }
         this._playerShenqiEffect = null;
      }
      
      public function get playerSpawnInfo() : PlayerMonsterSpawnInfo
      {
         return (_monsterSpawnInfo as MPlayerMonsterSpawnInfo).playerMonsterSpawnInfo;
      }
      
      public function convert2ForcedSkills(param1:Array) : Array
      {
         var _loc4_:MobSkillItem = null;
         var _loc5_:MobForcedSkillInfo = null;
         var _loc2_:Array = new Array();
         var _loc3_:MobSkillItem = new MobSkillItem();
         _loc3_.skillId = 0;
         _loc3_.skillLevel = 1;
         param1.push(_loc3_);
         for each(_loc4_ in param1)
         {
            if(Job0.Monster_not_support_skills.indexOf(_loc4_.skillId) == -1)
            {
               _loc5_ = new MobForcedSkillInfo();
               _loc5_.id = _loc4_.skillId;
               _loc5_.skillLevel = _loc4_.skillLevel;
               if(_loc5_.id == Job0.HEAL1 || _loc5_.id == Job0.HEAL2)
               {
                  _loc5_.skillRate = 50 * param1.length;
               }
               else
               {
                  _loc5_.skillRate = 50;
               }
               _loc2_.push(_loc5_);
            }
         }
         return _loc2_;
      }
      
      override protected function tickHitAndDie(param1:int) : void
      {
         if(isDie && !isUsedBySkillEffect && action != Action.dead)
         {
            setAction(Action.dead,true,false);
         }
         if(action == Action.dead && hasReachedAnimationEnd())
         {
            pause = true;
            dieAnimationEnd = true;
         }
      }
      
      override public function get bodyRect() : Rectangle
      {
         if(!this._bodyRect)
         {
            this._bodyRect = new Rectangle(-27,-95,54,95);
         }
         return this._bodyRect;
      }
      
      public function get charAnimation() : CharacterSprite
      {
         return animation as CharacterSprite;
      }
      
      override protected function initializeLook(param1:int) : void
      {
         _mobId = param1;
         this.charAnimation.skin = param1;
         this._onLoadMobData();
      }
      
      override public function get outerBodyRect() : Rectangle
      {
         if(this.bodyRect != null)
         {
            GeomUtil.copyRectangle(_outerBodyRect,this._bodyRect,direction == Direction.RIGHT);
            _outerBodyRect.offset(x,y);
         }
         return _outerBodyRect;
      }
      
      override public function set movementAction(param1:int) : void
      {
         super.movementAction = param1;
      }
      
      override public function isDoingAttackAction() : Boolean
      {
         return Action.isAttack(action);
      }
      
      override public function hit() : void
      {
      }
      
      override public function set objectId(param1:Number) : void
      {
         this._oid = param1;
      }
      
      override public function getMobName() : String
      {
         return this.playerSpawnInfo.name;
      }
      
      override protected function createAnimation() : void
      {
         animation = new CharacterSprite();
         addChild(animation);
         this.charAnimation.face = this.playerSpawnInfo.face;
         animation.setAction(Action.stand);
         animation.play();
      }
      
      override protected function tickAttack() : void
      {
         if(this.isDoingAttackAction() && hasReachedAnimationEnd())
         {
            setAction(Action.stand);
            isAttack = false;
            setVelocity({"x":0});
         }
         else if(!this.isDoingAttackAction() && isAttack)
         {
            isAttack = false;
         }
      }
      
      override public function get headPoint() : Point
      {
         return new Point(0,-95);
      }
   }
}

import com.mxw.data.MonsterSpawnInfo;
import com.mxw.data.PlayerMonsterSpawnInfo;

dynamic class MPlayerMonsterSpawnInfo extends MonsterSpawnInfo
{
   
   private var _sourceInfo:PlayerMonsterSpawnInfo;
   
   public var skills:Array = null;
   
   public var name:String = null;
   
   public var atkSpeed:int = 0;
   
   public var wlkSpeed:int = 0;
   
   public var face:int = 0;
   
   public function MPlayerMonsterSpawnInfo(param1:PlayerMonsterSpawnInfo)
   {
      super();
      this._sourceInfo = param1;
      objectId = param1.objectId;
      type = param1.type;
      id = param1.id;
      mapid = param1.mapid;
      position = param1.position;
      stance = param1.stance;
      startFootHold = param1.startFootHold;
      footHold = param1.footHold;
      effect = param1.effect;
      newSpawn = param1.newSpawn;
      firstAttack = param1.firstAttack;
      spawnPosition = param1.spawnPosition;
      this.face = param1.face;
      this.name = param1.name;
      this.atkSpeed = param1.atkSpeed;
      this.wlkSpeed = param1.wlkSpeed;
      this.skills = param1.skills;
   }
   
   public function get playerMonsterSpawnInfo() : PlayerMonsterSpawnInfo
   {
      return this._sourceInfo;
   }
}
