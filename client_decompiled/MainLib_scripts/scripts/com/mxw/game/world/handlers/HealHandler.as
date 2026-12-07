package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.enums.CocoBuffStatType;
   import com.mxw.data.utils.DataProtector;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.map.data.MapData;
   import com.mxw.map.data.MapDataHelper;
   import com.mxw.roles.Character;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.geom.Point;
   
   public class HealHandler extends AbstractHandler
   {
      
      public static const BIGUAN_TIME:int = 60000;
      
      public static const CD_REQUEST:int = 1000;
      
      private var _nowWeatherBuffType:int = -1;
      
      private var healLastTime:int = 60000;
      
      public var requestCDlast:int = 0;
      
      private var nowGotoDoubleHealId:int = 0;
      
      private var serverHealState:int = 0;
      
      private var _lastPlayerX:Number;
      
      private var _lastPlayerY:Number;
      
      private var _dataProtector:DataProtector = new DataProtector(1,[0]);
      
      private var oldPosition:Point;
      
      public function HealHandler()
      {
         super();
      }
      
      public static function getInstance() : HealHandler
      {
         return InstanceManager.createSingletonInstance(HealHandler);
      }
      
      public function get weatherBuffType() : int
      {
         return this._nowWeatherBuffType;
      }
      
      public function set nowInHeal(param1:Boolean) : void
      {
         this._dataProtector.writeIndex(0,param1 ? 1 : 0);
      }
      
      public function removeBuff(param1:int = 0) : void
      {
         var _loc2_:int = param1 == 0 ? 9000101 : 9000102;
         API.ui.content.buffPanel.removeBuff(_loc2_);
         if(param1 == 1)
         {
            SkillHandler.getInstance().cancelBuff([CocoBuffStatType.COUPLE_HEAL_RATE]);
         }
      }
      
      private function startHealSingle() : void
      {
         API.player.startHeal();
         this.showButtonWindow();
         this.addBuff(0);
      }
      
      private function tickGotoDoubleHeal(param1:int) : void
      {
         var _loc2_:Character = null;
         if(this.nowGotoDoubleHealId != 0)
         {
            if(!API.player.player_nowPathFinding)
            {
               this.requestToDoubleHealNoPathFind(this.nowGotoDoubleHealId);
               this.nowGotoDoubleHealId = 0;
            }
            else
            {
               _loc2_ = CharacterHandler.getInstance().getCharacter(this.nowGotoDoubleHealId);
               if(_loc2_ == null)
               {
                  API.ui.addNotice(LangUtil.get("SHUANGXIU_WARING_TXT_2"));
                  this.cancelGoToDoubleHeal();
               }
               else if(this.canRequestDoubleNow(_loc2_))
               {
                  API.player.forceSamplerSend();
                  API.client.requestDoubleHealInvite(this.nowGotoDoubleHealId);
                  this.cancelGoToDoubleHeal();
               }
            }
         }
      }
      
      private function addBuff(param1:int = 0) : void
      {
         var _loc2_:int = param1 == 0 ? 9000101 : 9000102;
         var _loc3_:String = StringTool.getSkillString(_loc2_);
         var _loc4_:String = StringTool.getSkillString(_loc2_,"desc");
         var _loc5_:DisplayObject = PicTool.getSkillPic(_loc2_);
         var _loc6_:Object = {
            "skillId":_loc2_,
            "name":_loc3_,
            "remainTime":int.MAX_VALUE,
            "totalTime":int.MAX_VALUE,
            "desc":_loc4_,
            "icon":_loc5_
         };
         this.removeBuff(0);
         this.removeBuff(1);
         API.ui.content.buffPanel.addBuff(_loc6_);
      }
      
      public function clear() : void
      {
         var _loc1_:Character = API.player;
         if(this.nowInHeal)
         {
            if(_loc1_.healPartnerId != 0)
            {
               _loc1_.stopDoubleHeal();
            }
            else
            {
               this.showButtonWindow(false);
               API.client.requestHealStop();
               _loc1_.stopHeal();
            }
            this.nowInHeal = false;
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Character = API.player;
         if(_loc2_ == null)
         {
            return;
         }
         if(this.requestCDlast > 0)
         {
            this.requestCDlast -= param1;
         }
         if(!this.nowInHeal && !_loc2_.isHit && _loc2_.movementAction == MovementAction.STAND && this.healLastTime > 0)
         {
            this.healLastTime -= param1;
            if(this.healLastTime <= 0 && !KuaFuManager.getInstance().isInKuaFuBattle)
            {
               this.requestHealStart();
            }
         }
         else if(this.nowInHeal && this.serverHealState != 0 && _loc2_.movementAction != MovementAction.SIT0 && _loc2_.movementAction != MovementAction.SIT1)
         {
            this.requestHealStop();
         }
         else if(this.nowInHeal && this.serverHealState != 0 && _loc2_.isHit)
         {
            this.requestHealStop();
         }
         else if(!this.nowInHeal)
         {
            this.healLastTime = BIGUAN_TIME;
         }
         if(this.nowInHeal)
         {
            if(this.oldPosition == null)
            {
               this.showButtonWindow(true);
            }
            else if(this._lastPlayerX != API.player.x || this._lastPlayerY != API.player.y)
            {
               this._lastPlayerX = API.player.x;
               this._lastPlayerY = API.player.y;
               this.oldPosition = API.player.localToGlobal(new Point());
               API.ui.content.showButtonsWindow(this.oldPosition.x,this.oldPosition.y + 20,true);
            }
         }
         this.tickGotoDoubleHeal(param1);
      }
      
      public function showButtonWindow(param1:Boolean = true) : void
      {
         var _loc2_:Point = API.player.localToGlobal(new Point());
         UI.getInstance().content.showButtonsWindow(_loc2_.x,_loc2_.y + 20,param1);
         if(!param1)
         {
            API.resetFocus();
         }
      }
      
      public function clearWeatherBuff() : void
      {
         if(this._nowWeatherBuffType != -1)
         {
            API.ui.content.buffPanel.removeBuff(this.getWeatherSkillIdFromType(this._nowWeatherBuffType));
            this._nowWeatherBuffType = -1;
         }
      }
      
      public function get nowInHeal() : Boolean
      {
         return this._dataProtector.readIndex(0) == 1;
      }
      
      public function cancelGoToDoubleHeal() : void
      {
         if(this.nowGotoDoubleHealId != 0)
         {
            this.nowGotoDoubleHealId = 0;
            API.player.stopPathFind();
         }
      }
      
      private function canRequestDoubleNow(param1:Character) : Boolean
      {
         var _loc2_:Boolean = Math.abs(API.player.x - param1.x) < 40 && Math.abs(API.player.y - param1.y) < 20;
         var _loc3_:Boolean = (MovementAction.STAND == API.player.movementAction || MovementAction.WALK == API.player.movementAction) && Boolean(API.player.grounded) && Boolean(API.player.landed) && API.player.currFoothold != null;
         return _loc2_ && _loc3_;
      }
      
      public function healStateChange(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:int = 0;
         var _loc5_:Character = null;
         var _loc6_:Character = null;
         if(param3 == DataCenter.getInstance().stats.id)
         {
            if(API.map.nowInNotFindPathMap)
            {
               this.nowInHeal = false;
               return;
            }
            API.player.healMain = false;
            API.player.healSinTime = 0;
            if(API.player.healPartnerId != 0)
            {
               API.player.healPartnerId = 0;
               API.player.y = API.player.healOriY;
               API.player.healMain = false;
               API.player.healSinTime = 0;
            }
            _loc4_ = this.serverHealState;
            this.serverHealState = param1;
            if(param1 != 0)
            {
               if(API.player.currFoothold == null)
               {
                  this.requestHealStop(true,true);
                  if(param1 == 2)
                  {
                     API.ui.addNotice(LangUtil.get("SHUANGXIU_WARING_TXT_6"));
                  }
                  return;
               }
               if(param1 == 2)
               {
                  _loc5_ = CharacterHandler.getInstance().getCharacter(param2);
                  if(!_loc5_)
                  {
                     return;
                  }
                  if(_loc5_.currFoothold == null)
                  {
                     this.requestHealStop(true,true);
                     API.ui.addNotice(LangUtil.get("SHUANGXIU_WARING_TXT_7"));
                     return;
                  }
               }
            }
            if(param1 == 0)
            {
               this.nowInHeal = false;
               this.endHeal();
            }
            else if(param1 == 1)
            {
               if(_loc4_ == 2)
               {
                  API.player.resetFoothold();
               }
               this.nowInHeal = true;
               this.startHealSingle();
            }
            else if(param1 == 2)
            {
               this.nowInHeal = true;
               API.player.healPartnerId = param2;
               this.startHealDouble(param2);
            }
         }
         else
         {
            _loc6_ = CharacterHandler.getInstance().getCharacter(param3);
            if(_loc6_)
            {
               _loc6_.healMain = false;
               _loc6_.healSinTime = 0;
               if(param1 == 0)
               {
                  _loc6_.healPartnerId = 0;
               }
               else if(param1 == 1)
               {
                  _loc6_.healPartnerId = 0;
               }
               else if(param1 == 2)
               {
                  _loc6_.healPartnerId = param2;
               }
            }
         }
      }
      
      public function checkMemory() : Boolean
      {
         return this._dataProtector.checkMemory();
      }
      
      public function requestHealStart(param1:Boolean = true) : void
      {
         if(!param1 && this.requestCDlast > 0)
         {
            return;
         }
         if(API.map.nowInNotFindPathMap)
         {
            this.nowInHeal = false;
            return;
         }
         if(!this.nowInHeal && Boolean(API.player.canHeal()))
         {
            Client.getInstance().requestHealStart();
            this.addBuff(0);
            this.nowInHeal = true;
            this.requestCDlast = CD_REQUEST;
         }
      }
      
      public function triggerHealState() : void
      {
         if(this.nowInHeal)
         {
            this.requestHealStop(false);
         }
         else
         {
            this.requestHealStart(false);
         }
      }
      
      public function requestToDoubleHeal(param1:int) : void
      {
         if(API.player.healPartnerId)
         {
            API.ui.addNotice(LangUtil.get("SHUANGXIU_WARING_TXT"));
            return;
         }
         var _loc2_:Character = CharacterHandler.getInstance().getCharacter(param1);
         if(_loc2_ == null)
         {
            API.ui.addNotice(LangUtil.get("SHUANGXIU_WARING_TXT_1"));
            return;
         }
         if(!this.canRequestDoubleNow(_loc2_))
         {
            this.nowGotoDoubleHealId = param1;
            API.player.pathFind(_loc2_.x,_loc2_.y);
            return;
         }
         API.player.forceSamplerSend();
         API.client.requestDoubleHealInvite(param1);
      }
      
      private function startHealDouble(param1:int) : void
      {
         var _loc4_:MapData = null;
         var _loc5_:MapDataHelper = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:* = undefined;
         var _loc2_:Character = API.player;
         var _loc3_:Character = CharacterHandler.getInstance().getCharacter(param1);
         if(_loc3_)
         {
            _loc2_.healPartnerId = param1;
            _loc2_.stopPathFind();
            _loc2_.setVelocity({
               "x":0,
               "y":0
            });
            _loc2_.setMovementAction(MovementAction.SIT1,true,false);
            _loc2_.prePosionBeforeDoubleHeal = new Point(_loc2_.x,_loc2_.y);
            _loc4_ = API.map.data;
            _loc5_ = _loc4_.helper;
            if(_loc2_.objectId < _loc3_.objectId)
            {
               _loc2_.direction = Direction.RIGHT;
               _loc6_ = (_loc3_.x + _loc2_.x) / 2;
               _loc7_ = _loc6_ - 25 - _loc2_.x;
               _loc8_ = _loc5_.getRushPositionInfo(_loc2_.getPosition(),_loc2_.currFoothold,_loc7_ > 0 ? Direction.RIGHT : Direction.LEFT,Math.abs(_loc7_));
               if(_loc8_)
               {
                  _loc2_.setFoothold(_loc8_.foothold,_loc8_.position);
               }
            }
            else
            {
               _loc2_.direction = Direction.LEFT;
               _loc6_ = (_loc3_.x + _loc2_.x) / 2;
               _loc7_ = _loc6_ + 25 - _loc2_.x;
               _loc8_ = _loc5_.getRushPositionInfo(_loc2_.getPosition(),_loc2_.currFoothold,_loc7_ > 0 ? Direction.RIGHT : Direction.LEFT,Math.abs(_loc7_));
               if(_loc8_)
               {
                  _loc2_.setFoothold(_loc8_.foothold,_loc8_.position);
               }
            }
            this.showButtonWindow();
            this.addBuff(1);
            if(param1 == API.dataCenter.spouseId && DataCenter.getInstance().getSkillLevel(Job0.couple4) > 0)
            {
               SkillHandler.getInstance().clientAddBuff(Job0.couple4,CocoBuffStatType.COUPLE_HEAL_RATE);
            }
         }
      }
      
      public function setWeatherBuff(param1:int = 0) : void
      {
         if(param1 < 0 || param1 > 9)
         {
            return;
         }
         this.clearWeatherBuff();
         this._nowWeatherBuffType = param1;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Buff,"Weather");
         _loc2_ = ObjectAccessor.getFromObject(_loc2_,param1 + "");
         var _loc3_:int = this.getWeatherSkillIdFromType(param1);
         var _loc4_:String = ObjectAccessor.getFromObject(_loc2_,"buffName") || "";
         var _loc5_:String = ObjectAccessor.getFromObject(_loc2_,"buffDesc") || "";
         var _loc6_:Object = ObjectAccessor.getFromObject(_loc2_,["icon","value"]);
         var _loc7_:ByteArrayImage = new ByteArrayImage();
         _loc7_.data = _loc6_;
         var _loc8_:MovieClip = new MovieClip();
         var _loc9_:Graphics = _loc8_.graphics;
         _loc9_.clear();
         _loc9_.beginFill(0,0);
         _loc9_.drawRect(0,0,40,40);
         _loc9_.endFill();
         _loc8_.addChild(_loc7_);
         var _loc10_:Object = {
            "skillId":_loc3_,
            "name":_loc4_,
            "remainTime":int.MAX_VALUE,
            "totalTime":int.MAX_VALUE,
            "desc":_loc5_,
            "icon":_loc8_
         };
         API.ui.content.buffPanel.autoRemove = false;
         API.ui.content.buffPanel.addBuff(_loc10_);
      }
      
      public function requestHealStop(param1:Boolean = true, param2:Boolean = false) : void
      {
         if(!param1 && this.requestCDlast > 0)
         {
            return;
         }
         if(param2)
         {
            Client.getInstance().requestHealStop();
         }
         if(this.nowInHeal)
         {
            this.removeBuff();
            if(!param2)
            {
               Client.getInstance().requestHealStop();
            }
            this.nowInHeal = false;
            this.requestCDlast = CD_REQUEST;
         }
      }
      
      public function requestToDoubleHealNoPathFind(param1:int) : void
      {
         if(API.player.healPartnerId)
         {
            API.ui.addNotice(LangUtil.get("SHUANGXIU_WARING_TXT_3"));
            return;
         }
         var _loc2_:Character = CharacterHandler.getInstance().getCharacter(param1);
         if(_loc2_ == null)
         {
            API.ui.addNotice(LangUtil.get("SHUANGXIU_WARING_TXT_4"));
            return;
         }
         if(!this.canRequestDoubleNow(_loc2_))
         {
            API.ui.addNotice(LangUtil.get("SHUANGXIU_WARING_TXT_5"));
            return;
         }
         API.player.forceSamplerSend();
         API.client.requestDoubleHealInvite(param1);
      }
      
      private function endHeal() : void
      {
         API.player.stopHeal();
         this.healLastTime = BIGUAN_TIME;
         this.showButtonWindow(false);
         this.oldPosition = null;
         this.removeBuff(0);
         this.removeBuff(1);
      }
      
      public function get idGoToDoubleHeal() : int
      {
         return this.nowGotoDoubleHealId;
      }
      
      public function getWeatherSkillIdFromType(param1:int) : int
      {
         return 9000201 + param1;
      }
   }
}

