package com.mxw.roles.avatar
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.TickMovie;
   import com.mxw.common.gameCommon.display.Animation;
   import com.mxw.common.gameCommon.display.CharacterItem;
   import com.mxw.common.gameCommon.display.InteractivePNG;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.chat.ChatBalloon;
   import com.mxw.data.enums.NpcQuestStatus;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   
   public class NPCSprite extends Animation implements INPCSprite
   {
      
      private var _speaks:Array;
      
      private var _npcFuncPane:RoleNamePane = null;
      
      private var _cx:Number = 0;
      
      private var _cy:Number = 0;
      
      private var _questStatus:int;
      
      private var _npcNamePane:RoleNamePane = null;
      
      private var _npcSpeakPane:ChatBalloon;
      
      private var _skin:int;
      
      private var ci:CharacterItem;
      
      private var _npcData:Object;
      
      private var _npcAction:String;
      
      private var _npcQuestIcon:TickMovie;
      
      public function NPCSprite()
      {
         super();
         this.ci = new CharacterItem();
         addChild(this.ci);
         this._npcNamePane = new RoleNamePane(16777215);
         this._npcFuncPane = new RoleNamePane(65280);
      }
      
      public function set skin(param1:int) : void
      {
         this._skin = param1;
         this._npcData = PicTool.getNPCObject(this._skin);
         this._speaks = this.getspeak();
         if(this._npcData != null)
         {
            this.initNPC();
         }
         else
         {
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteDatNpcSkin);
         }
      }
      
      override public function get delay() : int
      {
         if(_crtDelays == null)
         {
            return 100;
         }
         return int(_crtDelays[_frame]) || 100;
      }
      
      public function get skin() : int
      {
         return this._skin;
      }
      
      public function removeAllPane() : void
      {
         if(this)
         {
            if(Boolean(this._npcNamePane) && this.contains(this._npcNamePane))
            {
               this.removeChild(this._npcNamePane);
            }
            if(Boolean(this._npcFuncPane) && this.contains(this._npcFuncPane))
            {
               this.removeChild(this._npcFuncPane);
            }
            if(Boolean(this._npcQuestIcon) && this.contains(this._npcQuestIcon))
            {
               this.removeChild(this._npcQuestIcon);
            }
            if(Boolean(this._npcSpeakPane) && Boolean(API.overheadLayer) && Boolean(API.overheadLayer.contains(this._npcSpeakPane)))
            {
               API.overheadLayer.removeChild(this._npcSpeakPane);
            }
         }
      }
      
      public function speakWords(param1:String) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(this._questStatus != NpcQuestStatus.NONE)
         {
            return;
         }
         if(!this._npcSpeakPane)
         {
            this._npcSpeakPane = new ChatBalloon();
            this._npcSpeakPane.skin = ChatBalloon.NPC;
         }
         if(this.ci.bmd != null && Boolean(API.overheadLayer))
         {
            API.overheadLayer.addChild(this._npcSpeakPane);
            this._npcSpeakPane.x = this.cx;
            this._npcSpeakPane.y = this.cy - this.ci.bmd.height - 2;
         }
         this._npcSpeakPane.text = param1;
      }
      
      public function get charItem() : CharacterItem
      {
         return this.ci;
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
            this.ci.scaleX = 1;
         }
         else
         {
            this.ci.scaleX = -1;
         }
      }
      
      override public function get totalFrames() : int
      {
         return _crtTotalFrame;
      }
      
      override public function render() : void
      {
         this.generateCharacterItem(this._npcAction,_frame);
      }
      
      override public function tick(param1:int) : void
      {
         super.tick(param1);
         if(this._npcQuestIcon)
         {
            this._npcQuestIcon.tick(param1);
         }
      }
      
      private function oncompleteDatNpcSkin(param1:DatManagerEvent) : void
      {
         if(param1.datType != ImgType.Npc)
         {
            return;
         }
         this._npcData = PicTool.getNPCObject(this._skin);
         if(this._npcData != null)
         {
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteDatNpcSkin);
            this.initNPC();
            _frame = 0;
            _invalid = true;
            _actionEnd = false;
            this.calculate();
         }
      }
      
      protected function calculateAllActions() : void
      {
         var _loc2_:String = null;
         var _loc1_:Object = this._npcData;
         _crtAllActions = [];
         if(_loc1_)
         {
            for(_loc2_ in _loc1_)
            {
               if(_loc2_ != "info")
               {
                  _crtAllActions.push(_loc2_);
               }
            }
         }
      }
      
      override public function get allActions() : Array
      {
         return _crtAllActions;
      }
      
      private function initNPC() : void
      {
         var _loc1_:String = null;
         this.calculateAllActions();
         if(ObjectAccessor.getFromObject(this._npcData,["info","hideName"]) == 1)
         {
            if(this.contains(this._npcNamePane))
            {
               this.removeChild(this._npcNamePane);
            }
            if(this.contains(this._npcFuncPane))
            {
               this.removeChild(this._npcFuncPane);
            }
         }
         else
         {
            this.addChild(this._npcNamePane);
            this._npcNamePane.text = StringTool.getNpcString(this._skin) || "";
            this._npcNamePane.y = this._npcNamePane.paneHeight;
            _loc1_ = StringTool.getNpcString(this._skin,"func");
            if(Boolean(_loc1_) && _loc1_ != "")
            {
               this.addChild(this._npcFuncPane);
               this._npcFuncPane.text = _loc1_;
               this._npcFuncPane.y = this._npcNamePane.paneHeight + this._npcFuncPane.paneHeight - 5;
            }
         }
      }
      
      public function setQuestStatus(param1:int) : void
      {
         this._questStatus = param1;
         if(Boolean(this._npcQuestIcon) && this.contains(this._npcQuestIcon))
         {
            this.removeChild(this._npcQuestIcon);
         }
         if(Boolean(this._npcSpeakPane) && Boolean(API.overheadLayer) && Boolean(API.overheadLayer.contains(this._npcSpeakPane)))
         {
            API.overheadLayer.removeChild(this._npcSpeakPane);
         }
         this._npcQuestIcon = NPCQuestPopup.getQuestIcon(param1);
         if(null != this._npcQuestIcon)
         {
            this.addChild(this._npcQuestIcon);
            this._npcQuestIcon.x = 0;
            if(this.ci.bmd)
            {
               this._npcQuestIcon.y = -this.ci.bmd.height - 3;
            }
         }
      }
      
      override public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         return this.ci.bitmapHitTest();
      }
      
      public function endSpeakWords() : void
      {
         if(Boolean(this._npcSpeakPane) && Boolean(API.overheadLayer) && Boolean(API.overheadLayer.contains(this._npcSpeakPane)))
         {
            API.overheadLayer.removeChild(this._npcSpeakPane);
         }
      }
      
      public function getspeak() : Array
      {
         var _loc4_:String = null;
         var _loc1_:Array = [];
         var _loc2_:Object = ImgUtil.getImg(ImgType.String_,ImgType.Npc);
         _loc2_ = ObjectAccessor.getFromObject(_loc2_,ImgUtil.lpad(this._skin,8));
         var _loc3_:int = 0;
         while(_loc3_ < 100)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc2_,"n" + _loc3_);
            if(!(null != _loc4_ && _loc4_ != ""))
            {
               break;
            }
            _loc1_.push(_loc4_);
            _loc3_++;
         }
         return _loc1_;
      }
      
      public function renderReplace() : void
      {
         _waitingRes = true;
         this.ci.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_NPC);
         this.ci.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_NPC));
      }
      
      override public function get interactiveSprite() : DisplayObject
      {
         return this.ci;
      }
      
      public function get script() : String
      {
         return "";
      }
      
      public function get speak() : Array
      {
         return this._speaks;
      }
      
      public function generateCharacterItem(param1:String, param2:int) : void
      {
         var _loc4_:BitmapData = null;
         var _loc3_:Object = ObjectAccessor.getFromObject(this._npcData,[this._npcAction,param2 + ""]);
         if(_loc3_)
         {
            if(ObjectAccessor.getFromObject(_loc3_,"origin"))
            {
               _loc4_ = SwfLibManager.getInstance().getBitmapDataFromClassName(ObjectAccessor.getFromObject(_loc3_,["value","className"]));
               if(_loc4_ == null)
               {
                  _waitingRes = true;
                  this.ci.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_NPC);
                  this.ci.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_NPC));
                  SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(ObjectAccessor.getFromObject(_loc3_,["value","swfName"])),true,true);
               }
               else
               {
                  _waitingRes = false;
                  this.ci.data = _loc4_;
                  this.ci.setOrigin(ObjectAccessor.getFromObject(_loc3_,"origin"));
                  if(this._npcQuestIcon)
                  {
                     this._npcQuestIcon.y = -_loc4_.height - 5;
                  }
               }
               (this.ci as InteractivePNG).drawBitmapHitArea();
            }
         }
         else
         {
            _waitingRes = true;
            this.ci.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_NPC);
            this.ci.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_NPC));
         }
      }
      
      public function set cx(param1:Number) : void
      {
         this._cx = param1;
         this._npcNamePane.x = 0;
         this._npcFuncPane.x = 0;
         if(this._npcQuestIcon)
         {
            this._npcQuestIcon.x = 0;
         }
         if(this._npcSpeakPane)
         {
            this._npcSpeakPane.x = param1;
         }
      }
      
      public function set cy(param1:Number) : void
      {
         this._cy = param1;
         this._npcNamePane.y = this._npcNamePane.paneHeight;
         if(Boolean(this._npcFuncPane) && this.contains(this._npcFuncPane))
         {
            this._npcFuncPane.y = this._npcNamePane.paneHeight + this._npcFuncPane.paneHeight - 5;
         }
         if(Boolean(this._npcQuestIcon) && Boolean(this.ci.bmd))
         {
            this._npcQuestIcon.y = -this.ci.bmd.height - 5;
         }
         if(Boolean(this._npcSpeakPane) && Boolean(this.ci.bmd))
         {
            this._npcSpeakPane.x = this.cx;
            this._npcSpeakPane.y = this.cy - this.ci.bmd.height - 2;
         }
      }
      
      protected function calculate() : void
      {
         var _loc2_:String = null;
         var _loc1_:Object = ObjectAccessor.getFromObject(this._npcData,this._npcAction);
         _crtTotalFrame = 0;
         _crtDelays = [];
         if(_loc1_)
         {
            for(_loc2_ in _loc1_)
            {
               if(_loc2_ != "speak")
               {
                  var _loc6_:int = int(_crtTotalFrame + 1);
                  _crtTotalFrame = _loc6_;
                  _crtDelays[_loc2_] = ObjectAccessor.getFromObject(_loc1_,[_loc2_ + "","delay"]) || 0;
               }
            }
         }
      }
      
      public function set npcAction(param1:String) : void
      {
         if(this._npcAction != param1)
         {
            this._npcAction = param1;
            _frame = 0;
            _invalid = true;
            this.calculate();
         }
      }
      
      public function get cx() : Number
      {
         return this._cx;
      }
      
      public function get cy() : Number
      {
         return this._cy;
      }
      
      public function get npcAction() : String
      {
         return this._npcAction;
      }
   }
}

