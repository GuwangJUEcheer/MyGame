package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.war.WarFlag;
   import com.mxw.data.war.WarFlagColor;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.uifl.controls.smallMap.SmallMapHelper;
   import com.mxw.uifl.controls.smallMap.SmallMapWindow;
   import flash.geom.ColorTransform;
   import flash.utils.Dictionary;
   
   public class SmallMapHandler extends AbstractHandler
   {
      
      private var _mobMemberDic:Dictionary = new Dictionary();
      
      private var _smallMapWindow:SmallMapWindow;
      
      private var _charStatDic:Dictionary = new Dictionary();
      
      public var refreshPlayerPositionThisTick:Boolean = false;
      
      private var _flagStatDic:Dictionary = new Dictionary();
      
      public function SmallMapHandler()
      {
         super();
      }
      
      public static function getInstance() : SmallMapHandler
      {
         return InstanceManager.createSingletonInstance(SmallMapHandler);
      }
      
      public function getCharClassFromStat(param1:int) : String
      {
         switch(param1)
         {
            case 4:
               return SmallMapHelper.CLASS_MOB_BOSS_SKIN;
            case 2:
               return SmallMapHelper.CLASS_PARTYMASTER_SKIN;
            case 1:
               return SmallMapHelper.CLASS_PARTY_SKIN;
            case 3:
               return SmallMapHelper.CLASS_FRIEND_SKIN;
            case 5:
               return SmallMapHelper.CLASS_USER_SKIN;
            default:
               return null;
         }
      }
      
      public function removeNPC(param1:int) : void
      {
         this._smallMapWindow.removeNPC(param1);
      }
      
      public function removeFlag(param1:int) : void
      {
         if(Boolean(this._flagStatDic[param1]) && Boolean(this._smallMapWindow))
         {
            this._smallMapWindow.removeFlag(this._flagStatDic[param1]);
            delete this._flagStatDic[param1];
         }
      }
      
      public function updateMyPlayerStat(param1:int) : void
      {
         this._smallMapWindow.updateMyPlayerStat(this.getCharClassFromStat(param1));
      }
      
      public function addChar(param1:int, param2:int, param3:String) : void
      {
         var _loc4_:SmallMapHelper = null;
         var _loc5_:Character = CharacterHandler.getInstance().getCharacter(param1);
         var _loc6_:uint = 0;
         var _loc7_:ColorTransform = null;
         if(param2 == 0)
         {
            this.removeChar(param1);
         }
         else
         {
            if(this._charStatDic[param1])
            {
               _loc4_ = this._charStatDic[param1] as SmallMapHelper;
               if(_loc4_.charStat != param2)
               {
                  _loc4_.className = this.getCharClassFromStat(param2);
                  _loc4_.charStat = param2;
               }
            }
            else
            {
               _loc4_ = SmallMapHelper.getMCFromClassName(this.getCharClassFromStat(param2),param3);
               _loc4_.charStat = param2;
               this._smallMapWindow.addChar(_loc4_);
               this._charStatDic[param1] = _loc4_;
               if(_loc5_)
               {
                  this._smallMapWindow.setMcPosition(_loc4_,_loc5_.x,_loc5_.y);
               }
            }
            if(_loc5_)
            {
               if(_loc5_.isDarkSight)
               {
                  _loc4_.visible = false;
               }
               else
               {
                  _loc4_.visible = true;
               }
               _loc4_.transform.colorTransform = new ColorTransform();
               _loc6_ = _loc5_.shenqiColor;
               if(_loc6_ != 0 && param2 != 4)
               {
                  if(!API.map.nowInMuVsXiao)
                  {
                     _loc7_ = new ColorTransform();
                     _loc7_.color = _loc6_;
                     _loc4_.transform.colorTransform = _loc7_;
                  }
               }
            }
         }
      }
      
      public function checkSmallMapWindowInited() : void
      {
         this._smallMapWindow = API.ui.content.smallMapWindow;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:SmallMapHelper = null;
         var _loc5_:Character = null;
         var _loc6_:Monster = null;
         if(Boolean(API.player.positionChange) || this.refreshPlayerPositionThisTick)
         {
            this.refreshPlayerPositionThisTick = false;
            this._smallMapWindow.setPlayerPosition(API.player.x,API.player.y);
            if(API.ui.content.worldMap)
            {
               API.ui.content.worldMap.setPlayerPosition(API.player.x,API.player.y);
            }
         }
         for(_loc2_ in this._charStatDic)
         {
            _loc4_ = this._charStatDic[_loc2_];
            _loc5_ = API.characterHandler.getCharacter(_loc2_);
            if(_loc5_)
            {
               if(_loc5_.positionChange)
               {
                  this._smallMapWindow.setMcPosition(_loc4_,_loc5_.x,_loc5_.y);
               }
            }
            else
            {
               this.removeChar(_loc2_);
            }
         }
         for(_loc3_ in this._mobMemberDic)
         {
            _loc6_ = this._mobMemberDic[_loc3_];
            if(_loc6_.positionChange)
            {
               this._smallMapWindow.udpatedMobPos(_loc3_,_loc6_.x,_loc6_.y);
            }
         }
      }
      
      public function get hideMob() : int
      {
         if(!this._smallMapWindow)
         {
            return 0;
         }
         return this._smallMapWindow.hideMob;
      }
      
      public function addMob(param1:Monster) : void
      {
         if(Boolean(this._mobMemberDic[param1.objectId]) || !this._smallMapWindow)
         {
            return;
         }
         if(this._smallMapWindow.hideMob == 1)
         {
            return;
         }
         this._mobMemberDic[param1.objectId] = param1;
         this._smallMapWindow.addMob({
            "id":param1.objectId,
            "mobid":param1.mobId,
            "x":param1.x,
            "y":param1.y,
            "name":param1.getMobName(),
            "type":param1.mobInfo.boss
         });
      }
      
      public function getFlagClassName(param1:int) : String
      {
         var _loc2_:String = null;
         switch(param1)
         {
            case WarFlagColor.RED:
               _loc2_ = "minimap_flag_redSkin";
               break;
            case WarFlagColor.BLUE:
               _loc2_ = "minimap_flag_blueSkin";
               break;
            case WarFlagColor.YELLOW:
               _loc2_ = "minimap_flag_yellowSkin";
         }
         return _loc2_;
      }
      
      public function removeMob(param1:int) : void
      {
         if(Boolean(this._mobMemberDic[param1]) && Boolean(this._smallMapWindow))
         {
            this._smallMapWindow.removeMob(param1);
            delete this._mobMemberDic[param1];
         }
      }
      
      public function updateFlag(param1:int, param2:int) : void
      {
         var _loc3_:SmallMapHelper = null;
         var _loc4_:SmallMapHelper = null;
         _loc3_ = this._flagStatDic[param1];
         if(_loc3_)
         {
            _loc4_ = SmallMapHelper.getMCFromClassName(this.getFlagClassName(param2),"");
            _loc4_.x = _loc3_.x;
            _loc4_.y = _loc3_.y;
            this._smallMapWindow.removeFlag(_loc3_);
            this._smallMapWindow.addFlag(_loc4_);
            this._flagStatDic[param1] = _loc4_;
         }
      }
      
      public function addFlag(param1:WarFlag) : void
      {
         var _loc2_:SmallMapHelper = SmallMapHelper.getMCFromClassName(this.getFlagClassName(param1.color),"");
         this._smallMapWindow.addFlag(_loc2_);
         this._smallMapWindow.setMcPosition(_loc2_,param1.position.x,param1.position.y);
         this._flagStatDic[param1.objectId] = _loc2_;
      }
      
      public function setNpcStatus(param1:int, param2:int, param3:int) : void
      {
         this._smallMapWindow.setNpcStatus(param1,param2,param3);
      }
      
      public function removeChar(param1:int) : void
      {
         if(this._charStatDic[param1])
         {
            this._smallMapWindow.removeChar(this._charStatDic[param1] as SmallMapHelper);
            delete this._charStatDic[param1];
         }
      }
      
      public function removeAll() : void
      {
         this._smallMapWindow.removeAllNpc();
         this._smallMapWindow.removeAllPortal();
         this._mobMemberDic = new Dictionary();
         this._smallMapWindow.removeAllMob();
         this._charStatDic = new Dictionary();
         this._smallMapWindow.removeAllChar();
         this._flagStatDic = new Dictionary();
         this._smallMapWindow.removeAllFlag();
         this._smallMapWindow.removeMap();
      }
   }
}

