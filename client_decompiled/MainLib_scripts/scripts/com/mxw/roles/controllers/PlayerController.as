package com.mxw.roles.controllers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.data.enums.CocoBuffStatType;
   import com.mxw.roles.Character;
   import com.mxw.roles.enums.MovementAction;
   import flash.utils.getTimer;
   
   public class PlayerController extends KeyController
   {
      
      private var jinChuFuBenManger:JinChuFuBenRolesSpeedManager = JinChuFuBenRolesSpeedManager.getInstance();
      
      public function PlayerController()
      {
         super();
      }
      
      private function jumpDownTarget2() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.currFoothold = null;
         target.landed = false;
         target.setVelocity({
            "x":target.walkSpeed * this.jinChuFuBenManger.jtDownSpeedX,
            "y":target.jumpSpeed * this.jinChuFuBenManger.jtDownSpeedY
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      private function jumpRightTarget2() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.currFoothold = null;
         target.landed = false;
         target.setVelocity({
            "x":target.walkSpeed * this.jinChuFuBenManger.hjRightUpSpeedX,
            "y":target.jumpSpeed * this.jinChuFuBenManger.hjRightUpSpeedY
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      private function fastJumpUpTarget2() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.currFoothold = null;
         target.landed = false;
         target.setVelocity({
            "x":target.walkSpeed * this.jinChuFuBenManger.hjUpSpeedX,
            "y":target.jumpSpeed * this.jinChuFuBenManger.hjUpSpeedY
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      private function tickInJingSuMaps(param1:int) : void
      {
         if(_target.rightBlock && _target.direction == Direction.RIGHT)
         {
            moveLeftTarget();
         }
         else if(_target.leftBlock && _target.direction == Direction.LEFT)
         {
            moveRightTarget();
         }
         else if(target.movementAction == MovementAction.STAND)
         {
            if(_target.direction == Direction.LEFT)
            {
               moveLeftTarget();
            }
            else
            {
               moveRightTarget();
            }
         }
         var _loc2_:Boolean = keyManager.isDown(CONTROL_DOWN) && isDirInControl;
         var _loc3_:Boolean = keyManager.isDown(CONTROL_UP) && isDirInControl;
         var _loc4_:Boolean = keyManager.isDown(CONTROL_JUMP) && isDirInControl;
         if(target.movementAction == MovementAction.SIT1 && (target as Character).healPartnerId != 0)
         {
            if((_loc2_ || _loc3_) && Boolean(API.gameKey.canPlayerMove()))
            {
               API.gameKey.setKeyControl(1,0);
               API.ui.showMessageDialog(CNCore.SHUANGXIU_ZHONGDUAN,API.stage,__confirmMove,true,1 | 2);
               return;
            }
         }
         if(target.movementAction == MovementAction.JUMP)
         {
            if(target.grounded)
            {
               target.climbing = false;
               target.movementAction = MovementAction.STAND;
               target.setVelocity({"x":0});
               API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_LAND);
            }
         }
         if((target as Character).isMovementActionAAttack())
         {
            if(target.grounded)
            {
               target.climbing = false;
               target.setVelocity({"x":0});
            }
         }
         if(target.movementAction == MovementAction.WALK || target.movementAction == MovementAction.STAND || target.movementAction == MovementAction.SIT0)
         {
            if(_loc4_ && !_loc2_ && Boolean(API.gameKey.playerKeyEnable))
            {
               if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
               {
                  if(target.movementAction == MovementAction.WALK)
                  {
                     if(_target.direction == Direction.RIGHT)
                     {
                        jumpRightTarget();
                     }
                     else
                     {
                        jumpLeftTarget();
                     }
                  }
                  else
                  {
                     jumpUpTarget();
                  }
                  API.ui.content.closeNPCWindow();
                  _loc4_ = false;
               }
               else if(getTimer() - lastPressTime > pressInterval)
               {
                  API.ui.addNotice(CN.WARNING_NO_JUMP);
                  lastPressTime = getTimer();
               }
            }
            if(_loc4_ && _loc2_ && Boolean(API.gameKey.playerKeyEnable))
            {
               if(Boolean(target.currFoothold && !target.currFoothold.forbidFallDown) && Boolean(!target.currFoothold.isBottom) && !target.currFoothold.isVertical)
               {
                  if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
                  {
                     jumpDownTarget();
                     API.ui.content.closeNPCWindow();
                     _loc4_ = false;
                  }
                  else if(getTimer() - lastPressTime > pressInterval)
                  {
                     API.ui.addNotice(CN.WARNING_NO_JUMP);
                     lastPressTime = getTimer();
                  }
               }
            }
         }
         if(target.movementAction == MovementAction.ROPE || target.movementAction == MovementAction.LADDER || target.movementAction == MovementAction.STAND || target.movementAction == MovementAction.WALK)
         {
            if(!target.grounded)
            {
               target.movementAction = MovementAction.JUMP;
               target.grounded = false;
               target.climbing = false;
               target.currFoothold = null;
               target.landed = false;
               API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
            }
         }
         tickPortal(param1);
         tickPickUpDropItems(param1);
      }
      
      private function jumpLeftTarget2() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.currFoothold = null;
         target.landed = false;
         target.setVelocity({
            "x":target.walkSpeed * this.jinChuFuBenManger.hjLeftUpSpeedX,
            "y":target.jumpSpeed * this.jinChuFuBenManger.hjLeftUpSpeedY
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      private function jumpRightDownTarget2() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.direction = Direction.RIGHT;
         target.movementAction = MovementAction.JUMP;
         target.currFoothold = null;
         target.landed = false;
         target.setVelocity({
            "x":target.walkSpeed * this.jinChuFuBenManger.hjRightDownSpeedX,
            "y":target.jumpSpeed * this.jinChuFuBenManger.hjRightDownSpeedY
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      private function toZheFan() : void
      {
         if(_target.direction == Direction.LEFT)
         {
            moveRightTarget();
         }
         else
         {
            moveLeftTarget();
         }
      }
      
      private function jumpUpTarget2() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.currFoothold = null;
         target.landed = false;
         target.setVelocity({
            "x":target.walkSpeed * this.jinChuFuBenManger.jtUpSpeedX,
            "y":target.jumpSpeed * this.jinChuFuBenManger.jtUpSpeedY
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      private function jumpLeftDownTarget2() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.direction = Direction.LEFT;
         target.movementAction = MovementAction.JUMP;
         target.currFoothold = null;
         target.landed = false;
         target.setVelocity({
            "x":target.walkSpeed * this.jinChuFuBenManger.hjLeftDownSpeedX,
            "y":target.jumpSpeed * this.jinChuFuBenManger.hjLeftDownSpeedY
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      public function onTouchItem(param1:int) : void
      {
         switch(param1)
         {
            case 15037001:
               this.toZheFan();
               break;
            case 15037002:
               this.jumpDownTarget2();
               break;
            case 15037003:
               this.jumpUpTarget2();
               break;
            case 15037004:
               this.fastJumpUpTarget2();
               break;
            case 15037005:
               this.fastJumpDownTarget2();
               break;
            case 15037006:
               target.direction = Direction.LEFT;
               this.jumpLeftTarget2();
               break;
            case 15037007:
               target.direction = Direction.RIGHT;
               this.jumpRightTarget2();
               break;
            case 15037008:
               this.jumpLeftDownTarget2();
               break;
            case 15037009:
               this.jumpRightDownTarget2();
         }
      }
      
      private function fastJumpDownTarget2() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.currFoothold = null;
         target.landed = false;
         target.setVelocity({
            "x":target.walkSpeed * this.jinChuFuBenManger.hjDownSpeedX,
            "y":target.jumpSpeed * this.jinChuFuBenManger.hjDownSpeedY
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      override public function tick(param1:int) : void
      {
         if(API.map.nowInNotFindPathMap)
         {
            this.tickInJingSuMaps(param1);
         }
         else
         {
            super.tick(param1);
         }
      }
   }
}

