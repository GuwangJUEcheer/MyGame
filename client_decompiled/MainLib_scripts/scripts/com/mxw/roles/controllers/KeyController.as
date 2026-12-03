package com.mxw.roles.controllers
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.KeyManager;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.MCFromDatDefine;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.enums.CocoBuffStatType;
   import com.mxw.game.world.handlers.MonsterHandler;
   import com.mxw.map.data.LadderRope;
   import com.mxw.map.data.MapDataHelper;
   import com.mxw.map.data.Portal;
   import com.mxw.map.path.Joint;
   import com.mxw.map.path.MapJoint;
   import com.mxw.map.path.MapPathFinder;
   import com.mxw.map.path.PathFinder;
   import com.mxw.map.renders.PortalRender;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.skills.CommonAttack;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.GuaJiEvent;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.utils.clearTimeout;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class KeyController extends AbstractController
   {
      
      public static var CONTROL_LEFT:int = KeyCode.KEY_LEFT;
      
      public static var CONTROL_RIGHT:int = KeyCode.KEY_RIGHT;
      
      public static var CONTROL_DOWN:int = KeyCode.KEY_DOWN;
      
      public static var CONTROL_UP:int = KeyCode.KEY_UP;
      
      protected static const PICKDELAY:int = 100;
      
      public var portalTo:Portal;
      
      private var _nowPathFinding:Boolean = false;
      
      private var _tempJumpLadderPathObj:Object;
      
      private var _internalPortalPathObj:Object;
      
      private var _nowMapJointIndex:int = 0;
      
      private var _tbtimeId:int;
      
      private var _pointMoveTo:Point;
      
      protected var _pickLeft:int = 0;
      
      private var _mapPathFinder:MapPathFinder;
      
      protected var pressInterval:int = 1000;
      
      public var movingToMap:Boolean;
      
      private var prePathFindLadderRopDirection:int = 0;
      
      private var _dirInControlObj:Object = {};
      
      protected var keyManager:KeyManager = KeyManager.getInstance();
      
      private var _aryMapJoint:Array;
      
      private var lastNoticeMapTime:int;
      
      private var _aryJoint:Array;
      
      protected var portalColdTime:int = 200;
      
      private var _pathFindingTip:MCFromDatDefine;
      
      protected var portalPastTime:int = 0;
      
      private var _nowWalkingToMap:Boolean = false;
      
      private var _movingToJoint:Boolean = false;
      
      public var showLoadingTip:Boolean;
      
      private var pathFinder:PathFinder;
      
      protected var lastPressTime:int = 0;
      
      public var _movingtoLife:Boolean;
      
      private var _jointState:int = 0;
      
      public var movingtoMapId:int;
      
      private var _isDirInControl:Boolean = true;
      
      private var _isInJingSuMaps:Boolean = true;
      
      private var _nowJointIndex:int = 0;
      
      private var _timeId:int;
      
      private var _tempPathFindObj:Object;
      
      private var _movingtoLifeId:int;
      
      public function KeyController()
      {
         super();
      }
      
      public static function get CONTROL_JUMP() : int
      {
         return API.gameKey.CONTROL_JUMP;
      }
      
      public static function get CONTROL_PICKUP() : int
      {
         return API.gameKey.CONTROL_PICKUP;
      }
      
      private function openTbWindown(param1:int) : void
      {
         clearTimeout(this._tbtimeId);
         API.marryTableHandler.tbRequestCanJiaMarryTable(param1);
      }
      
      public function get pathFindStateEnable() : Boolean
      {
         return (target.movementAction == MovementAction.STAND || target.movementAction == MovementAction.SIT0 || target.movementAction == MovementAction.SIT1 || target.movementAction == MovementAction.LADDER || target.movementAction == MovementAction.JUMP || target.movementAction == MovementAction.ROPE || target.movementAction == MovementAction.WALK) && !this.targetCharacter.isDie && !this.isDownMoveKey();
      }
      
      protected function moveLeftTarget() : void
      {
         target.direction = Direction.LEFT;
         target.setVelocity({"x":-target.walkSpeed});
         target.movementAction = MovementAction.WALK;
      }
      
      private function triggerPathFindAction() : void
      {
         var _loc2_:int = 0;
         var _loc3_:MapJoint = null;
         var _loc4_:MapJoint = null;
         var _loc5_:int = 0;
         var _loc6_:MapJoint = null;
         var _loc7_:Joint = null;
         var _loc8_:Joint = null;
         if(this.movingtoLifeId != 0 && !this._nowWalkingToMap)
         {
            if(this.movingtoLifeId > 0)
            {
               _loc2_ = int(API.npcHandler.getObjIdByNpcId(this.movingtoLifeId));
               if(API.npcHandler.canTalkToNpc(_loc2_))
               {
                  API.npcHandler.talkToNPC(_loc2_);
                  this._timeId = setTimeout(this.sendNpcTalkCmd,500,_loc2_);
                  API.npcHandler.directionNPC(_loc2_);
                  this.movingtoLifeId = 0;
                  this.portalTo = null;
                  this.stopPathFindInMap();
                  target.movementAction = MovementAction.STAND;
                  target.setVelocity({
                     "x":0,
                     "y":0
                  });
                  if(this._nowWalkingToMap)
                  {
                     _loc3_ = this._aryMapJoint[this._nowMapJointIndex];
                     _loc3_.reached = true;
                  }
                  return;
               }
            }
            else if(this.movingtoLifeId > -10000)
            {
               if(API.marryTableHandler.canTalkToTable(this.movingtoLifeId))
               {
                  this._tbtimeId = setTimeout(this.openTbWindown,500,this.movingtoLifeId);
                  this.movingtoLifeId = 0;
                  this.portalTo = null;
                  this.stopPathFindInMap();
                  target.movementAction = MovementAction.STAND;
                  target.setVelocity({
                     "x":0,
                     "y":0
                  });
                  if(this._nowWalkingToMap)
                  {
                     _loc4_ = this._aryMapJoint[this._nowMapJointIndex];
                     _loc4_.reached = true;
                  }
                  return;
               }
            }
         }
         if(this.nowPathFinding && !this._tempJumpLadderPathObj && (this._aryJoint == null || this._aryJoint.length < this._nowJointIndex + 1))
         {
            var _loc9_:Object = this._internalPortalPathObj;
            if(this.movingtoLifeId != 0 && !this._nowWalkingToMap)
            {
               if(this.movingtoLifeId > 0)
               {
                  _loc5_ = int(API.npcHandler.getObjIdByNpcId(this.movingtoLifeId));
                  if(_loc5_ != 0)
                  {
                     API.npcHandler.talkToNPC(_loc5_);
                     API.client.requestNPCTalk(_loc5_);
                     API.npcHandler.directionNPC(_loc5_);
                  }
               }
            }
            else if(!this._nowWalkingToMap && this.portalTo != null)
            {
               this.triggerPortal();
            }
            if(!this._nowWalkingToMap)
            {
               this.movingtoLifeId = 0;
            }
            this.portalTo = null;
            this.stopPathFindInMap();
            if(_loc9_ != null)
            {
               this._internalPortalPathObj = null;
               this._tempJumpLadderPathObj = _loc9_;
            }
            if(this._nowWalkingToMap)
            {
               _loc6_ = this._aryMapJoint[this._nowMapJointIndex];
               _loc6_.reached = true;
            }
            return;
         }
         var _loc1_:* = this._aryJoint[this._nowJointIndex];
         if(!this._movingToJoint)
         {
            if(_loc1_ is Point)
            {
               this._movingToJoint = true;
               this._pointMoveTo = (_loc1_ as Point).clone();
               this.movePlayerToPoint(this._pointMoveTo);
               this._jointState = _loc1_.x > target.x ? Joint.WALK_RIGHT : Joint.WALK_LEFT;
               return;
            }
            _loc7_ = _loc1_ as Joint;
            if(this._jointState == 0)
            {
               this._pointMoveTo = _loc7_.fromPosition.clone();
               this._movingToJoint = true;
               this.movePlayerToPoint(this._pointMoveTo);
               this._jointState = _loc7_.fromPosition.x > target.x ? int(-Joint.WALK_RIGHT) : int(-Joint.WALK_LEFT);
            }
            else if(this._jointState == int.MAX_VALUE)
            {
               _loc8_ = this._aryJoint[this._nowJointIndex - 1];
               if(_loc8_.toBodyhold.data is LadderRope)
               {
                  this._pointMoveTo = _loc7_.fromPosition.clone();
                  if(_loc8_.method == Joint.CLIMB_UP)
                  {
                     this.climbUpTarget((_loc8_.toBodyhold.data as LadderRope).l);
                     this._jointState = -Joint.CLIMB_UP;
                     this._movingToJoint = true;
                  }
                  else if(_loc8_.method == Joint.CLIMB_DOWN)
                  {
                     this.climbDownTarget((_loc8_.toBodyhold.data as LadderRope).l);
                     this._jointState = -Joint.CLIMB_DOWN;
                     this._movingToJoint = true;
                  }
               }
               else
               {
                  this._pointMoveTo = _loc7_.fromPosition.clone();
                  if(this._pointMoveTo.x > target.x)
                  {
                     this.moveRightTarget();
                     this._jointState = -Joint.WALK_RIGHT;
                     this._movingToJoint = true;
                  }
                  else
                  {
                     this.moveLeftTarget();
                     this._jointState = -Joint.WALK_LEFT;
                     this._movingToJoint = true;
                  }
               }
            }
            else if(this._jointState == int.MIN_VALUE)
            {
               this._movingToJoint = true;
               this._pointMoveTo = _loc7_.toPosition.clone();
               this._jointState = _loc7_.method;
               this._movingToJoint = true;
               switch(_loc7_.method)
               {
                  case Joint.WALK_LEFT:
                     this.moveLeftTarget();
                     break;
                  case Joint.WALK_RIGHT:
                     this.moveRightTarget();
                     break;
                  case Joint.CLIMB_UP:
                     if(_loc7_.toBodyhold.data is LadderRope)
                     {
                        this.climbUpTarget((_loc7_.toBodyhold.data as LadderRope).l);
                     }
                     else
                     {
                        this.climbUpTarget((_loc7_.fromBodyhold.data as LadderRope).l);
                     }
                     break;
                  case Joint.CLIMB_DOWN:
                     if(_loc7_.toBodyhold.data is LadderRope)
                     {
                        this.climbDownTarget((_loc7_.toBodyhold.data as LadderRope).l);
                     }
                     else
                     {
                        this.climbDownTarget((_loc7_.fromBodyhold.data as LadderRope).l);
                     }
                     break;
                  case Joint.JUMP_UP:
                     if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
                     {
                        this.jumpUpTarget();
                     }
                     else
                     {
                        API.ui.addNotice(CN.WARNING_NO_JUMP_PATHING);
                        this.stopPathFind();
                        if(API.guajiHandler.isStart)
                        {
                           API.guajiHandler.signCurTgtWrong();
                        }
                     }
                     break;
                  case Joint.JUMP_DOWN:
                     if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
                     {
                        this.jumpDownTarget();
                     }
                     else
                     {
                        API.ui.addNotice(CN.WARNING_NO_JUMP_PATHING);
                        this.stopPathFind();
                        if(API.guajiHandler.isStart)
                        {
                           API.guajiHandler.signCurTgtWrong();
                        }
                     }
                     break;
                  case Joint.JUMP_LEFT:
                     if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
                     {
                        this.jumpLeftTarget();
                     }
                     else
                     {
                        API.ui.addNotice(CN.WARNING_NO_JUMP_PATHING);
                        this.stopPathFind();
                        if(API.guajiHandler.isStart)
                        {
                           API.guajiHandler.signCurTgtWrong();
                        }
                     }
                     break;
                  case Joint.JUMP_RIGHT:
                     if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
                     {
                        this.jumpRightTarget();
                     }
                     else
                     {
                        API.ui.addNotice(CN.WARNING_NO_JUMP_PATHING);
                        this.stopPathFind();
                        if(API.guajiHandler.isStart)
                        {
                           API.guajiHandler.signCurTgtWrong();
                        }
                     }
                     break;
                  default:
                     this._movingToJoint = false;
               }
            }
         }
      }
      
      public function stopPathFindInMap() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Monster = null;
         var _loc3_:GuaJiEvent = null;
         if(this._nowPathFinding)
         {
            this._nowJointIndex = 0;
            this.nowPathFinding = false;
            this._aryJoint = null;
            this._movingToJoint = false;
            if(!this._nowWalkingToMap)
            {
               this.movingtoLife = false;
               this.movingtoLifeId = 0;
            }
            if(API.guajiHandler.lockAutoMobId != -1 && API.guajiHandler.lockAutoMapId == API.map.data.id)
            {
               if(API.guajiHandler.lockAutoMobId >= 4000000 && API.guajiHandler.lockAutoMobId <= 4000015)
               {
                  _loc1_ = CommonAttack.toArray(MonsterHandler.getInstance().monsters);
                  _loc2_ = CommonAttack.getNearMonsterByPoint(new Point(API.player.x,API.player.y),_loc1_);
                  if(_loc2_)
                  {
                     API.targetHandler.gotoCapturePet(_loc2_);
                  }
               }
               else
               {
                  _loc3_ = new GuaJiEvent(GuaJiEvent.START_GUAJI);
                  _loc3_.settingInfo = CharacterConfig.getInstance();
                  EventManager.dispatchEvent(_loc3_);
               }
               API.guajiHandler.lockAutoMobId = -1;
               API.guajiHandler.lockAutoMapId = -1;
            }
            if(API.overheadLayer.contains(this.PathFindDst))
            {
               API.overheadLayer.removeChild(this.PathFindDst);
            }
            if(API.stage.contains(this.PathFindingTip))
            {
               API.stage.removeChild(this.PathFindingTip);
            }
            this._tempJumpLadderPathObj = null;
            this.prePathFindLadderRopDirection = 0;
         }
      }
      
      protected function moveRightTarget() : void
      {
         target.direction = Direction.RIGHT;
         target.setVelocity({"x":target.walkSpeed});
         target.movementAction = MovementAction.WALK;
      }
      
      private function triggerWalkPathFind() : void
      {
         var _loc2_:int = 0;
         if(this._aryMapJoint == null || this._aryMapJoint.length < this._nowMapJointIndex + 1)
         {
            this._nowWalkingToMap = false;
            this.movingToMap = false;
            return;
         }
         var _loc1_:MapJoint = this._aryMapJoint[this._nowMapJointIndex];
         if(!this._nowPathFinding && _loc1_.mapId == API.map.data.id)
         {
            this.nowPathFinding = true;
            _loc2_ = this.pathFind(_loc1_.portal.x,_loc1_.portal.y - 5,this.movingtoLifeId);
            if(_loc2_ <= 0)
            {
               this.stopPathFind();
            }
         }
      }
      
      public function isDownMoveKey() : Boolean
      {
         return this.keyManager.isDown(CONTROL_DOWN) || this.keyManager.isDown(CONTROL_UP) || this.keyManager.isDown(CONTROL_LEFT) || this.keyManager.isDown(CONTROL_RIGHT) || this.keyManager.isDown(CONTROL_JUMP);
      }
      
      protected function jumpLeftTarget() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.setVelocity({
            "x":-target.walkSpeed,
            "y":-target.jumpSpeed
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      public function get PathFindDst() : MovieClip
      {
         return InstanceManager.createSingletonInstance("PathFindDstSkin") as MovieClip;
      }
      
      protected function triggerPortal() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Portal = null;
         if(this.portalTo != null)
         {
            target.hitPortal = this.portalTo;
         }
         else
         {
            target.checkPortal();
         }
         if(target.hitPortal != null)
         {
            if([2,7].indexOf(target.hitPortal.pt) != -1)
            {
               _loc1_ = StringTool.getReqLevelFromMapId(target.hitPortal.tm);
               if(API.dataCenter.playerLevel >= _loc1_)
               {
                  _loc2_ = target.hitPortal.id;
                  target.setVelocity({
                     "x":0,
                     "y":0
                  });
                  target.setMovementAction(MovementAction.STAND);
                  API.world.changeMap(_loc2_);
                  target.hitPortal = null;
               }
               else
               {
                  API.ui.addNotice(CN.replaceString(CNCore.MAP_NO_ENTRAY,_loc1_));
                  this.stopPathFind();
               }
            }
            else if(target.hitPortal.pt == 10)
            {
               _loc3_ = target.mapData.getPortalByFilter({"pn":target.hitPortal.tn});
               target.setPosition({
                  "x":_loc3_.x,
                  "y":_loc3_.y - 5
               });
               target.hitPortal = _loc3_;
               target.currFoothold = null;
               target.setVelocity({"y":5});
               this.portalPastTime = 0;
               this.targetCharacter.cameraTurnThisTick = true;
               this.targetCharacter.forceSamplerSend();
            }
         }
      }
      
      public function triggerInternalPortal(param1:Portal) : void
      {
         var _loc2_:Portal = target.mapData.getPortalByFilter({"pn":param1.tn});
         if(_loc2_ == null)
         {
            return;
         }
         this.stopPathFindInMap();
         this.portalTo = null;
         target.setPosition({
            "x":_loc2_.x,
            "y":_loc2_.y - 5
         });
         target.hitPortal = _loc2_;
         target.currFoothold = null;
         target.setVelocity({"y":5});
         this.portalPastTime = 0;
         this.targetCharacter.cameraTurnThisTick = true;
         this.targetCharacter.forceSamplerSend();
      }
      
      public function moveToInternalPortal(param1:Portal) : void
      {
         if(Math.abs(target.x - param1.x) <= 48 && Math.abs(target.y - param1.y) <= 58)
         {
            this.triggerInternalPortal(param1);
            return;
         }
         var _loc2_:int = this.pathFind(param1.x,param1.y - 5,0,true,false);
         if(_loc2_ == 1)
         {
            this.portalTo = param1;
         }
      }
      
      public function moveToPortal(param1:Portal) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param1.pt == 10)
         {
            this.moveToInternalPortal(param1);
            return;
         }
         if(Math.abs(target.x - param1.x) <= 48 && Math.abs(target.y - param1.y) <= 58)
         {
            this.portalTo = param1;
            this.triggerPortal();
            this.portalTo = null;
            return;
         }
         var _loc2_:int = this.pathFind(param1.x,param1.y - 5,0,true,false);
         if(_loc2_ == 1)
         {
            this.portalTo = param1;
         }
      }
      
      public function initComboRun() : void
      {
         var _loc1_:Object = API.gameKey.getDirKeyCode();
         CONTROL_LEFT = _loc1_.left;
         CONTROL_RIGHT = _loc1_.right;
         CONTROL_UP = _loc1_.up;
         CONTROL_DOWN = _loc1_.down;
      }
      
      protected function jumpUpTarget() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.setVelocity({
            "x":0,
            "y":-target.jumpSpeed
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      private function weatherEndWalkPathFind() : void
      {
         var _loc1_:MapJoint = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this._nowWalkingToMap)
         {
            if(!this._nowPathFinding)
            {
               _loc1_ = this._aryMapJoint[this._nowMapJointIndex];
               if(_loc1_.reached)
               {
                  _loc2_ = StringTool.getReqLevelFromMapId(_loc1_.portal.tm);
                  if(API.dataCenter.playerLevel >= _loc2_)
                  {
                     _loc3_ = _loc1_.portal.id;
                     target.setVelocity({
                        "x":0,
                        "y":0
                     });
                     target.setMovementAction(MovementAction.STAND);
                     API.world.changeMap(_loc3_);
                     ++this._nowMapJointIndex;
                  }
                  else
                  {
                     API.ui.addNotice(CN.replaceString(CNCore.MAP_NO_ENTRAY,_loc2_.toString()));
                     this.stopPathFind();
                  }
               }
            }
         }
      }
      
      protected function movePlayerToPoint(param1:Point) : void
      {
         if(target.x < param1.x)
         {
            this.moveRightTarget();
         }
         else if(target.x > param1.x)
         {
            this.moveLeftTarget();
         }
      }
      
      protected function climbDownTarget(param1:int) : void
      {
         target.checkLadder();
         target.movementAction = param1 == 1 ? MovementAction.LADDER : MovementAction.ROPE;
         target.climbing = true;
         target.grounded = true;
         target.setVelocity({
            "x":0,
            "y":target.climbSpeed
         });
         target.setPosition({
            "x":target.x,
            "y":target.y
         });
      }
      
      protected function tickPortal(param1:int) : void
      {
         var _loc2_:PortalRender = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Portal = null;
         this.portalPastTime += param1;
         if(!API.gameKey.canPlayerMove())
         {
            return;
         }
         target.checkPortal();
         if(this.portalPastTime < this.portalColdTime)
         {
            return;
         }
         if(this.keyManager.isDown(CONTROL_UP))
         {
            if(target.hitPortal != null)
            {
               if([2,7].indexOf(target.hitPortal.pt) != -1)
               {
                  _loc2_ = API.map.getPortalRender(target.hitPortal.id);
                  if(_loc2_)
                  {
                     if(_loc2_.portalEnabled)
                     {
                        _loc3_ = StringTool.getReqLevelFromMapId(target.hitPortal.tm);
                        if(API.dataCenter.playerLevel >= _loc3_)
                        {
                           _loc4_ = target.hitPortal.id;
                           target.setVelocity({
                              "x":0,
                              "y":0
                           });
                           target.setMovementAction(MovementAction.STAND);
                           API.world.changeMap(_loc4_);
                           target.hitPortal = null;
                           this.portalPastTime = 0;
                        }
                        else
                        {
                           _loc5_ = getTimer();
                           if(_loc5_ - this.lastNoticeMapTime > 2000)
                           {
                              this.lastNoticeMapTime = _loc5_;
                              API.ui.addNotice(CN.replaceString(CNCore.MAP_NO_ENTRAY,_loc3_));
                           }
                        }
                     }
                     else
                     {
                        API.ui.addNotice(CNCore.DOOR_NO_ENTRAY_MONSTER);
                     }
                  }
               }
               else if(target.hitPortal.pt == 10)
               {
                  _loc6_ = target.mapData.getPortalByFilter({"pn":target.hitPortal.tn});
                  target.setPosition({
                     "x":_loc6_.x,
                     "y":_loc6_.y - 5
                  });
                  target.hitPortal = _loc6_;
                  target.currFoothold = null;
                  target.setVelocity({"y":5});
                  this.portalPastTime = 0;
                  this.targetCharacter.cameraTurnThisTick = true;
                  this.targetCharacter.forceSamplerSend();
               }
            }
         }
      }
      
      private function sendNpcTalkCmd(param1:int) : void
      {
         clearTimeout(this._timeId);
         API.client.requestNPCTalk(param1);
      }
      
      public function get PathFindingTip() : MovieClip
      {
         if(this._pathFindingTip == null)
         {
            this._pathFindingTip = new MCFromDatDefine("Effect_PathFindingTip");
            this._pathFindingTip.autoTick = true;
            this._pathFindingTip.fps = 40;
            this._pathFindingTip.mouseEnabled = this._pathFindingTip.mouseChildren = false;
         }
         return this._pathFindingTip;
      }
      
      protected function tickPickUpDropItems(param1:int) : void
      {
         var _loc2_:* = undefined;
         this._pickLeft += param1;
         if(this._pickLeft > PICKDELAY)
         {
            this._pickLeft = 0;
            if(this.keyManager.isDown(CONTROL_PICKUP))
            {
               if(!API.dropItemHandler.onRoadGoToPickUp())
               {
                  _loc2_ = API.dropItemHandler.getOnePickableDropItem();
                  if(_loc2_)
                  {
                     API.dropItemHandler.gotoPickUpItem(_loc2_);
                  }
               }
            }
         }
      }
      
      private function weatherEndPathFindAction() : void
      {
         if(this._movingToJoint)
         {
            if((this._jointState == -Joint.WALK_LEFT || this._jointState == Joint.WALK_LEFT) && target.velocity.x != -target.walkSpeed)
            {
               target.setVelocity({"x":-target.walkSpeed});
            }
            else if((this._jointState == -Joint.WALK_RIGHT || this._jointState == Joint.WALK_RIGHT) && target.velocity.x != target.walkSpeed)
            {
               target.setVelocity({"x":target.walkSpeed});
            }
            switch(this._jointState)
            {
               case -Joint.WALK_LEFT:
               case -Joint.WALK_RIGHT:
                  if(target.x < this._pointMoveTo.x + 5 && this._jointState == -Joint.WALK_LEFT || target.x > this._pointMoveTo.x - 5 && this._jointState == -Joint.WALK_RIGHT)
                  {
                     this._movingToJoint = false;
                     this._jointState = int.MIN_VALUE;
                     target.x = this._pointMoveTo.x;
                     target.y = this._pointMoveTo.y;
                  }
                  break;
               case Joint.WALK_LEFT:
               case Joint.WALK_RIGHT:
                  if(target.x < this._pointMoveTo.x + 5 && this._jointState == Joint.WALK_LEFT || target.x > this._pointMoveTo.x - 5 && this._jointState == Joint.WALK_RIGHT)
                  {
                     this._movingToJoint = false;
                     this._jointState = int.MAX_VALUE;
                     ++this._nowJointIndex;
                     target.x = this._pointMoveTo.x;
                     target.y = this._pointMoveTo.y;
                  }
                  else if(target.direction == Direction.LEFT && target.leftBlock || target.direction == Direction.RIGHT && target.rightBlock)
                  {
                     this._movingToJoint = false;
                     this._jointState = int.MAX_VALUE;
                     ++this._nowJointIndex;
                  }
                  break;
               case Joint.JUMP_DOWN:
               case Joint.JUMP_UP:
               case Joint.JUMP_LEFT:
               case Joint.JUMP_RIGHT:
                  if(Boolean(target.currFoothold) && target.landed)
                  {
                     target.movementAction = MovementAction.STAND;
                     target.setVelocity({
                        "x":0,
                        "y":0
                     });
                     target.x = this._pointMoveTo.x;
                     target.y = this._pointMoveTo.y;
                     target.currFoothold = new MapDataHelper(API.map.data).getFootholdBelow(this._pointMoveTo);
                     this._movingToJoint = false;
                     this._jointState = int.MAX_VALUE;
                     ++this._nowJointIndex;
                  }
                  if(this._jointState == Joint.JUMP_LEFT && target.x < this._pointMoveTo.x || this._jointState == Joint.JUMP_RIGHT && target.x > this._pointMoveTo.x)
                  {
                     target.x = this._pointMoveTo.x;
                     target.setVelocity({"x":0});
                  }
                  break;
               case -Joint.CLIMB_DOWN:
               case -Joint.CLIMB_UP:
                  if(Math.abs(this._pointMoveTo.x - target.x) < 10 && (this._jointState == -Joint.CLIMB_DOWN || this._jointState == -Joint.CLIMB_UP && target.y < this._pointMoveTo.y + 5))
                  {
                     this._movingToJoint = false;
                     this._jointState = int.MIN_VALUE;
                     target.x = this._pointMoveTo.x;
                     target.y = this._pointMoveTo.y - 5;
                     target.climbing = false;
                     target.grounded = false;
                     target.movementAction = MovementAction.STAND;
                     target.setVelocity({
                        "x":0,
                        "y":0
                     });
                  }
                  else if(this._jointState == -Joint.CLIMB_UP)
                  {
                     target.setVelocity({"y":-target.climbSpeed});
                  }
                  else
                  {
                     target.setVelocity({"y":target.climbSpeed});
                  }
                  break;
               case Joint.CLIMB_UP:
               case Joint.CLIMB_DOWN:
                  if(Math.abs(this._pointMoveTo.x - target.x) < 10 && (this._jointState == Joint.CLIMB_DOWN && target.y > this._pointMoveTo.y - 5 || this._jointState == Joint.CLIMB_UP && target.y < this._pointMoveTo.y + 5))
                  {
                     this._movingToJoint = false;
                     this._jointState = int.MAX_VALUE;
                     ++this._nowJointIndex;
                     target.x = this._pointMoveTo.x;
                     target.y = this._pointMoveTo.y - 5;
                     target.climbing = false;
                     target.grounded = false;
                     target.movementAction = MovementAction.STAND;
                     target.setVelocity({
                        "x":0,
                        "y":0
                     });
                  }
                  else if(this._jointState == Joint.CLIMB_UP)
                  {
                     target.setVelocity({"y":-target.climbSpeed});
                  }
                  else
                  {
                     target.setVelocity({"y":target.climbSpeed});
                  }
            }
         }
      }
      
      public function pathFind(param1:Number, param2:Number, param3:int = 0, param4:Boolean = false, param5:Boolean = false) : int
      {
         var _loc6_:Point = null;
         var _loc7_:Array = null;
         var _loc8_:Point = null;
         var _loc9_:Boolean = false;
         var _loc10_:Portal = null;
         if(API.map.nowInNotFindPathMap)
         {
            API.ui.addNotice(LangUtilCore.get("NOT_PATH_FIND"));
            return 0;
         }
         if(API.map.data.id == 410000000 && (target.y < 850 && param2 > 850 || target.y > 850 && param2 < 850))
         {
            _loc10_ = target.mapData.getPortalByFilter({"pn":(target.y < 850 ? "west01" : "east00")});
            if(_loc10_ != null)
            {
               this._internalPortalPathObj = {
                  "xto":param1,
                  "yto":param2,
                  "lifeid":param3,
                  "forceToStopCurrPath":param4,
                  "showtip":param5
               };
               this.portalTo = _loc10_;
               param1 = _loc10_.x;
               param2 = _loc10_.y - 5;
               _loc9_ = true;
            }
         }
         param1 = Math.max(API.map.leftUsefulX + 10,param1);
         param1 = Math.min(API.map.rightUsefulX - 10,param1);
         if(target.movementAction == MovementAction.ROPE || target.movementAction == MovementAction.LADDER || (target.currFoothold == null || !target.grounded || !target.landed))
         {
            _loc6_ = new MapDataHelper(API.map.data).getPointOnFootholdBelow(new Point(param1,param2));
            this._tempJumpLadderPathObj = {
               "xto":param1,
               "yto":param2,
               "lifeid":param3,
               "forceToStopCurrPath":param4,
               "showtip":param5
            };
            if(target.movementAction == MovementAction.ROPE || target.movementAction == MovementAction.LADDER)
            {
               if(_loc6_.y > target.y)
               {
                  this.prePathFindLadderRopDirection = -1;
                  this.climbDownTarget(target.movementAction == MovementAction.LADDER ? 1 : 0);
               }
               else
               {
                  this.prePathFindLadderRopDirection = 1;
                  this.climbUpTarget(target.movementAction == MovementAction.LADDER ? 1 : 0);
               }
            }
            else
            {
               this.prePathFindLadderRopDirection = 0;
            }
            this.PathFindDst.x = _loc6_.x;
            this.PathFindDst.y = _loc6_.y;
            API.overheadLayer.addChild(this.PathFindDst);
            this.PathFindDst.mouseEnabled = false;
            if(param5)
            {
               this.PathFindingTip.x = Config.STAGE_WIDTH / 2;
               this.PathFindingTip.y = 110;
               API.stage.addChild(this.PathFindingTip);
               this.PathFindingTip.mouseEnabled = false;
               API.petHandler.fuShenPet();
            }
            else if(API.stage.contains(this.PathFindingTip))
            {
               API.stage.removeChild(this.PathFindingTip);
            }
            return 1;
         }
         if(API.player.healPartnerId != 0 && API.player.movementAction == MovementAction.SIT1)
         {
            this._tempPathFindObj = {
               "xto":param1,
               "yto":param2,
               "lifeid":param3,
               "forceToStopCurrPath":param4,
               "showtip":param5
            };
            API.gameKey.setKeyControl(1,0);
            API.ui.showMessageDialog(CNCore.SHUANGXIU_ZHONGDUAN,API.stage,this.__confirm,true,1 | 2);
            return 1;
         }
         if(this.targetCharacter.isDie)
         {
            API.ui.addNotice(CNCore.NOWALKING_SIWANG);
            return 0;
         }
         if(target.movementAction != MovementAction.STAND && target.movementAction != MovementAction.WALK && target.movementAction != MovementAction.SIT0 && target.movementAction != MovementAction.SIT1)
         {
            return 0;
         }
         this.movingtoLifeId = param3;
         if(this.pathFindStateEnable)
         {
            if(this.pathFinder == null || this.pathFinder.mapData.id != API.map.data.id)
            {
               this.pathFinder = new PathFinder(API.map.data);
            }
            API.dropItemHandler.stopCaptureSword();
            _loc7_ = this.pathFinder.getPath(new Point(target.x,target.y),new Point(param1,param2));
            if(Boolean(_loc7_) && _loc7_.length > 0)
            {
               API.ui.content.closeNPCWindow();
               if(param4)
               {
                  this.stopPathFind();
               }
               this._aryJoint = _loc7_;
               this._nowJointIndex = 0;
               this._jointState = 0;
               this.nowPathFinding = true;
               this._movingToJoint = false;
               _loc8_ = this._aryJoint[this._aryJoint.length - 1] as Point;
               this.PathFindDst.x = _loc8_.x;
               this.PathFindDst.y = _loc8_.y;
               API.overheadLayer.addChild(this.PathFindDst);
               this.PathFindDst.mouseEnabled = false;
               if(param5 || this._nowWalkingToMap)
               {
                  this.PathFindingTip.x = Config.STAGE_WIDTH / 2;
                  this.PathFindingTip.y = 110;
                  API.stage.addChild(this.PathFindingTip);
                  this.PathFindingTip.mouseEnabled = false;
                  API.petHandler.fuShenPet();
               }
               else if(API.stage.contains(this.PathFindingTip))
               {
                  API.stage.removeChild(this.PathFindingTip);
               }
               return _loc9_ ? 2 : 1;
            }
            if(_loc9_)
            {
               this._internalPortalPathObj = null;
               this.portalTo = null;
            }
            API.ui.addNotice(CN.PATH_FIND_FAIL);
            return -1;
         }
         return 0;
      }
      
      public function get nowInLadderToPathFind() : Boolean
      {
         return this._tempJumpLadderPathObj != null;
      }
      
      private function get targetCharacter() : Character
      {
         return target as Character;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc8_:MapJoint = null;
         var _loc9_:int = 0;
         var _loc10_:Point = null;
         var _loc11_:int = 0;
         var _loc12_:Point = null;
         var _loc13_:int = 0;
         var _loc14_:Number = Number(NaN);
         if(this._tempJumpLadderPathObj)
         {
            if(target.movementAction == MovementAction.STAND && target.currFoothold != null && target.grounded && target.landed)
            {
               this.pathFind(this._tempJumpLadderPathObj.xto,this._tempJumpLadderPathObj.yto,this._tempJumpLadderPathObj.lifeid,this._tempJumpLadderPathObj.forceToStopCurrPath,this._tempJumpLadderPathObj.showtip);
               this._tempJumpLadderPathObj = null;
               this.prePathFindLadderRopDirection = 0;
               return;
            }
         }
         if(this.movingToMap)
         {
            this.movingToMap = false;
            if(this._mapPathFinder == null)
            {
               this._mapPathFinder = MapPathFinder.getInstance();
            }
            this._aryMapJoint = this._mapPathFinder.getPath(API.map.data.id,this.movingtoMapId);
            if(Boolean(this._aryMapJoint) && this._aryMapJoint.length > 0)
            {
               this._nowWalkingToMap = true;
               this._nowMapJointIndex = 0;
               _loc8_ = this._aryMapJoint[this._nowMapJointIndex];
               if(!this._nowPathFinding && _loc8_.mapId == API.map.data.id)
               {
                  this.nowPathFinding = true;
                  _loc9_ = this.pathFind(_loc8_.portal.x,_loc8_.portal.y - 5,this.movingtoLifeId);
                  if(_loc9_ <= 0)
                  {
                     this.stopPathFind();
                  }
               }
            }
            else
            {
               API.ui.addNotice(CNCore.PATH_NO_MAP);
               this._nowWalkingToMap = false;
               this.movingToMap = false;
               this.movingtoLife = false;
               this.movingtoLifeId = 0;
               this.movingtoMapId = 0;
            }
         }
         else if(this.movingtoLife && !this._nowWalkingToMap)
         {
            if(!(API.map.data.id == this.movingtoMapId && this.pathFindStateEnable))
            {
               return;
            }
            if(this.movingtoLifeId > 0)
            {
               _loc10_ = StringTool.getNPCPosition(this.movingtoMapId,this.movingtoLifeId);
               if(_loc10_)
               {
                  _loc11_ = this.pathFind(_loc10_.x,_loc10_.y,this.movingtoLifeId);
                  if(_loc11_ < 0)
                  {
                     this.movingtoLife = false;
                     this.movingtoLifeId = 0;
                  }
                  else
                  {
                     this.movingtoLife = false;
                  }
               }
               else
               {
                  this.movingtoLife = false;
                  this.movingtoLifeId = 0;
               }
            }
            else if(this.movingtoLifeId < 0)
            {
               _loc12_ = StringTool.getOneMobPostion(this.movingtoMapId,-this.movingtoLifeId);
               if(_loc12_)
               {
                  _loc13_ = this.pathFind(_loc12_.x,_loc12_.y,this.movingtoLifeId);
                  if(_loc13_ < 0)
                  {
                     this.movingtoLife = false;
                     this.movingtoLifeId = 0;
                  }
                  else
                  {
                     this.movingtoLife = false;
                  }
               }
               else
               {
                  this.movingtoLife = false;
                  this.movingtoLifeId = 0;
               }
            }
         }
         if(target.movementAction == MovementAction.DIE)
         {
            target.setVelocity({"x":0});
            return;
         }
         if(this._nowPathFinding && this.targetCharacter.isDie)
         {
            this.stopPathFind();
         }
         if(this.isDownMoveKey() && this._nowPathFinding)
         {
            API.targetHandler.cancelCapture();
            API.dropItemHandler.stopCaptureSword();
            API.dropItemHandler.resetCurItemGotoPickup();
            this.stopPathFind();
         }
         if(this.isDownMoveKey())
         {
            API.targetHandler.stopEverything();
            API.dropItemHandler.stopCaptureSword();
            API.dropItemHandler.resetCurItemGotoPickup();
            if(this._tempJumpLadderPathObj != null)
            {
               this._tempJumpLadderPathObj = null;
               this.prePathFindLadderRopDirection = 0;
            }
            if(API.overheadLayer.contains(this.PathFindDst))
            {
               API.overheadLayer.removeChild(this.PathFindDst);
            }
            if(API.stage.contains(this.PathFindingTip))
            {
               API.stage.removeChild(this.PathFindingTip);
            }
         }
         if(!this._tempJumpLadderPathObj)
         {
            if(this._nowWalkingToMap)
            {
               if(this._nowPathFinding)
               {
                  this.weatherEndPathFindAction();
                  this.triggerPathFindAction();
                  this.tickPickUpDropItems(param1);
                  return;
               }
               if(this.pathFindStateEnable)
               {
                  this.weatherEndWalkPathFind();
                  this.triggerWalkPathFind();
               }
            }
            else if(this._nowPathFinding)
            {
               this.weatherEndPathFindAction();
               this.triggerPathFindAction();
               this.tickPickUpDropItems(param1);
               return;
            }
         }
         var _loc2_:Boolean = this.keyManager.isDown(CONTROL_DOWN) && this.isDirInControl;
         var _loc3_:Boolean = this.keyManager.isDown(CONTROL_UP) && this.isDirInControl;
         var _loc4_:Boolean = this.keyManager.isDown(CONTROL_LEFT) && this.isDirInControl;
         var _loc5_:Boolean = this.keyManager.isDown(CONTROL_RIGHT) && this.isDirInControl;
         var _loc6_:Boolean = this.keyManager.isDown(CONTROL_JUMP) && this.isDirInControl;
         Util.CE_Init();
         var _loc7_:Boolean = Boolean(API.dataCenter.isJumpTwo);
         Util.CE_Check();
         if(_loc3_ || _loc2_ || this.prePathFindLadderRopDirection != 0)
         {
            target.checkLadder();
         }
         if(target.movementAction == MovementAction.SIT1 && (target as Character).healPartnerId != 0)
         {
            if((_loc2_ || _loc3_ || _loc4_ || _loc5_) && Boolean(API.gameKey.canPlayerMove()))
            {
               API.gameKey.setKeyControl(1,0);
               API.ui.showMessageDialog(CNCore.SHUANGXIU_ZHONGDUAN,API.stage,this.__confirmMove,true,1 | 2);
               return;
            }
         }
         if(target.movementAction == MovementAction.WALK)
         {
            if(_loc4_ && _loc5_ || !_loc4_ && !_loc5_ || !API.gameKey.playerKeyEnable)
            {
               target.movementAction = MovementAction.STAND;
               target.setVelocity({"x":0});
            }
         }
         if(target.movementAction == MovementAction.STAND || target.movementAction == MovementAction.WALK || target.movementAction == MovementAction.SIT0)
         {
            if(_loc5_ && !_loc4_ && Boolean(API.gameKey.playerKeyEnable))
            {
               target.direction = Direction.RIGHT;
               target.movementAction = MovementAction.WALK;
               target.setVelocity({"x":target.walkSpeed});
               API.ui.content.closeNPCWindow();
            }
            if(!_loc5_ && _loc4_ && Boolean(API.gameKey.playerKeyEnable))
            {
               target.direction = Direction.LEFT;
               target.movementAction = MovementAction.WALK;
               target.setVelocity({"x":-target.walkSpeed});
               API.ui.content.closeNPCWindow();
            }
         }
         if(target.movementAction == MovementAction.ROPE || target.movementAction == MovementAction.LADDER)
         {
            if((_loc3_ || this.prePathFindLadderRopDirection == 1) && !_loc2_ && Boolean(API.gameKey.playerKeyEnable))
            {
               target.setVelocity({"y":-target.climbSpeed});
            }
            if(!_loc3_ && (_loc2_ || this.prePathFindLadderRopDirection == -1) && Boolean(API.gameKey.playerKeyEnable))
            {
               if(target.landed && target.grounded && Boolean(target.currFoothold))
               {
                  target.movementAction = MovementAction.STAND;
                  target.climbing = false;
               }
               else
               {
                  target.setVelocity({"y":target.climbSpeed});
               }
            }
            if((!_loc3_ && !_loc2_ || !API.gameKey.playerKeyEnable) && this.prePathFindLadderRopDirection == 0)
            {
               target.setVelocity({"y":0},true);
            }
         }
         if(target.movementAction == MovementAction.ROPE || target.movementAction == MovementAction.LADDER)
         {
            if(target.landed && this.prePathFindLadderRopDirection == -1)
            {
               target.movementAction = MovementAction.STAND;
               target.climbing = false;
               target.grounded = true;
            }
         }
         if(_loc3_ || _loc2_)
         {
            target.checkLadder();
         }
         if(target.movementAction == MovementAction.STAND || target.movementAction == MovementAction.SIT0)
         {
            if(_loc3_ && target.canClimb && target.climbType != 2 && Boolean(API.gameKey.playerKeyEnable))
            {
               target.movementAction = target.isLadder ? MovementAction.LADDER : MovementAction.ROPE;
               target.climbing = true;
               target.grounded = true;
               target.landed = false;
               target.currFoothold = null;
               target.setVelocity({
                  "x":0,
                  "y":-target.climbSpeed
               });
               target.setPosition({
                  "x":target.x,
                  "y":target.y - 2
               });
               API.ui.content.closeNPCWindow();
            }
            if(_loc2_ && target.canClimb && target.climbType != 0 && Boolean(API.gameKey.playerKeyEnable))
            {
               target.movementAction = target.isLadder ? MovementAction.LADDER : MovementAction.ROPE;
               target.climbing = true;
               target.grounded = true;
               target.landed = false;
               target.currFoothold = null;
               target.setVelocity({
                  "x":0,
                  "y":target.climbSpeed
               });
               target.setPosition({
                  "x":target.x,
                  "y":target.y + 2
               });
               API.ui.content.closeNPCWindow();
            }
         }
         if(target.movementAction == MovementAction.JUMP)
         {
            if(_loc3_ && target.canClimb && target.climbType != 2 && Boolean(API.gameKey.playerKeyEnable))
            {
               target.movementAction = target.isLadder ? MovementAction.LADDER : MovementAction.ROPE;
               target.climbing = true;
               target.grounded = true;
               target.setVelocity({"x":0});
            }
         }
         if(target.movementAction == MovementAction.JUMP && Boolean(API.gameKey.playerKeyEnable))
         {
            if(_loc5_)
            {
               target.direction = Direction.RIGHT;
            }
            else if(_loc4_)
            {
               target.direction = Direction.LEFT;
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
         if(target.movementAction == MovementAction.ROPE || target.movementAction == MovementAction.LADDER && Boolean(API.gameKey.playerKeyEnable))
         {
            if(_loc6_ && _loc4_ && !_loc5_)
            {
               target.climbing = false;
               target.grounded = false;
               target.movementAction = MovementAction.JUMP;
               target.direction = Direction.LEFT;
               target.setVelocity({
                  "x":-target.walkSpeed,
                  "y":-target.jumpSpeed / 2
               });
               API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
            }
            if(_loc6_ && !_loc4_ && _loc5_)
            {
               target.climbing = false;
               target.grounded = false;
               target.movementAction = MovementAction.JUMP;
               target.direction = Direction.RIGHT;
               target.setVelocity({
                  "x":target.walkSpeed,
                  "y":-target.jumpSpeed / 2
               });
               API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
            }
         }
         if(target.movementAction == MovementAction.ROPE || target.movementAction == MovementAction.LADDER || target.movementAction == MovementAction.STAND || target.movementAction == MovementAction.WALK)
         {
            if(!target.grounded)
            {
               target.movementAction = MovementAction.JUMP;
               target.grounded = false;
               target.climbing = false;
               API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
            }
         }
         if(target.movementAction == MovementAction.WALK || target.movementAction == MovementAction.STAND || target.movementAction == MovementAction.SIT0)
         {
            if(_loc6_ && _loc4_ && !_loc5_ && Boolean(API.gameKey.playerKeyEnable))
            {
               if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
               {
                  target.climbing = false;
                  target.grounded = false;
                  target.movementAction = MovementAction.JUMP;
                  target.setVelocity({
                     "x":-target.walkSpeed,
                     "y":-target.jumpSpeed
                  });
                  if(_loc7_)
                  {
                     this.keyManager.setKeyEnable(CONTROL_JUMP);
                  }
                  API.ui.content.closeNPCWindow();
                  API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
                  _loc6_ = false;
               }
               else if(getTimer() - this.lastPressTime > this.pressInterval)
               {
                  API.ui.addNotice(CN.WARNING_NO_JUMP);
                  this.lastPressTime = getTimer();
               }
            }
            if(_loc6_ && _loc5_ && !_loc4_ && Boolean(API.gameKey.playerKeyEnable))
            {
               if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
               {
                  target.climbing = false;
                  target.grounded = false;
                  target.movementAction = MovementAction.JUMP;
                  target.setVelocity({
                     "x":target.walkSpeed,
                     "y":-target.jumpSpeed
                  });
                  if(_loc7_)
                  {
                     this.keyManager.setKeyEnable(CONTROL_JUMP);
                  }
                  API.ui.content.closeNPCWindow();
                  API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
                  _loc6_ = false;
               }
               else if(getTimer() - this.lastPressTime > this.pressInterval)
               {
                  API.ui.addNotice(CN.WARNING_NO_JUMP);
                  this.lastPressTime = getTimer();
               }
            }
            if(_loc6_ && _loc2_ && !_loc4_ && !_loc5_ && Boolean(API.gameKey.playerKeyEnable))
            {
               if(target.currFoothold && !target.currFoothold.forbidFallDown && !target.currFoothold.isBottom && !target.currFoothold.isVertical)
               {
                  if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
                  {
                     target.climbing = false;
                     target.grounded = false;
                     target.movementAction = MovementAction.JUMP;
                     target.y += 5;
                     target.setVelocity({
                        "x":0,
                        "y":0
                     });
                     API.ui.content.closeNPCWindow();
                     API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
                     _loc6_ = false;
                  }
                  else if(getTimer() - this.lastPressTime > this.pressInterval)
                  {
                     API.ui.addNotice(CN.WARNING_NO_JUMP);
                     this.lastPressTime = getTimer();
                  }
               }
            }
            if(_loc6_ && !this.keyManager.anyKeyDown(CONTROL_LEFT,CONTROL_RIGHT,CONTROL_DOWN) && Boolean(API.gameKey.playerKeyEnable))
            {
               if(!API.skillHandler.hasBuff(CocoBuffStatType.LOSE_JUMP))
               {
                  target.climbing = false;
                  target.grounded = false;
                  target.movementAction = MovementAction.JUMP;
                  target.setVelocity({
                     "x":0,
                     "y":-target.jumpSpeed
                  });
                  if(_loc7_)
                  {
                     this.keyManager.setKeyEnable(CONTROL_JUMP);
                  }
                  API.ui.content.closeNPCWindow();
                  API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
                  _loc6_ = false;
               }
               else if(getTimer() - this.lastPressTime > this.pressInterval)
               {
                  API.ui.addNotice(CN.WARNING_NO_JUMP);
                  this.lastPressTime = getTimer();
               }
            }
         }
         if(_loc6_ && !_loc2_ && target.movementAction == MovementAction.JUMP && _loc7_ && target.isJumpTwo == false)
         {
            _loc14_ = 0;
            if(_loc4_ && !_loc5_)
            {
               _loc14_ = -target.walkSpeed;
            }
            else if(!_loc4_ && _loc5_)
            {
               _loc14_ = target.walkSpeed;
            }
            target.setVelocity({
               "x":_loc14_,
               "y":-target.jumpSpeed
            });
            this.keyManager.setKeyEnable(CONTROL_JUMP);
            target.isJumpTwo = true;
            API.skillHandler.setSkillCooltime(Job0.dantian7,SkillDataTool.getSkillCooltime(Job0.dantian7,1));
         }
         this.tickPortal(param1);
         this.tickPickUpDropItems(param1);
      }
      
      public function stopPathFind() : void
      {
         if(this._nowWalkingToMap)
         {
            this._nowWalkingToMap = false;
            this._nowMapJointIndex = 0;
            this._aryMapJoint = null;
            this.movingToMap = false;
            this.movingtoLife = false;
            this.movingtoLifeId = 0;
            this.movingtoMapId = 0;
         }
         this.stopPathFindInMap();
      }
      
      protected function jumpDownTarget() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.y += 5;
         target.setVelocity({
            "x":0,
            "y":0
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      public function get isDirInControl() : Boolean
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:* = this._dirInControlObj;
         var _loc4_:int = 0;
         var _loc5_:* = _loc3_;
         var _loc6_:int = 0;
         var _loc7_:* = _loc5_;
         var _loc8_:int = 0;
         var _loc9_:* = _loc7_;
         for(_loc1_ in _loc9_)
         {
            return false;
         }
         return true;
      }
      
      protected function jumpRightTarget() : void
      {
         target.climbing = false;
         target.grounded = false;
         target.movementAction = MovementAction.JUMP;
         target.setVelocity({
            "x":target.walkSpeed,
            "y":-target.jumpSpeed
         });
         API.soundPlayer.play(SoundConstants.SOUND_MOVEMENT_JUMP);
      }
      
      public function set movingtoLifeId(param1:int) : void
      {
         this._movingtoLifeId = param1;
      }
      
      public function set movingtoLife(param1:Boolean) : void
      {
         this._movingtoLife = param1;
      }
      
      protected function __confirmMove(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
         }
      }
      
      public function set nowPathFinding(param1:Boolean) : void
      {
         this._nowPathFinding = param1;
      }
      
      public function get movingtoLifeId() : int
      {
         return this._movingtoLifeId;
      }
      
      protected function climbUpTarget(param1:int) : void
      {
         target.checkLadder();
         target.movementAction = param1 == 1 ? MovementAction.LADDER : MovementAction.ROPE;
         target.climbing = true;
         target.grounded = true;
         target.setVelocity({
            "x":0,
            "y":-target.climbSpeed
         });
         target.setPosition({
            "x":target.x,
            "y":target.y
         });
      }
      
      public function get movingtoLife() : Boolean
      {
         return this._movingtoLife;
      }
      
      public function get nowPathFinding() : Boolean
      {
         return this._nowPathFinding || this._tempJumpLadderPathObj != null;
      }
      
      private function __confirm(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
            this.pathFind(this._tempPathFindObj.xto,this._tempPathFindObj.yto,this._tempPathFindObj.lifeid,this._tempPathFindObj.forceToStopCurrPath,this._tempPathFindObj.showtip);
         }
         this._tempPathFindObj = null;
      }
      
      public function setDirInControl(param1:Boolean, param2:String) : void
      {
         if(param1 == true)
         {
            delete this._dirInControlObj[param2];
         }
         else
         {
            this._dirInControlObj[param2] = false;
         }
      }
      
      public function resizeHandler(param1:int, param2:int) : void
      {
         param1 = Math.max(Config.STAGE_MIN_WIDTH,Math.min(param1,Config.STAGE_MAX_WIDTH));
         param2 = Math.max(Config.STAGE_MIN_HEIGHT,Math.min(param1,Config.STAGE_MAX_HEIGHT));
         this.PathFindingTip.x = param1 / 2;
         this.PathFindingTip.y = 110;
      }
   }
}

