package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DepthManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.BiGuanWindowEvent;
   import com.mxw.uifl.events.MessageTipPane2Event;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class MessageTipPane2 extends MWindow
   {
      
      public static const TYPE_LING_JIANG:int = 0;
      
      public static const TYPE_GET_BI_GUAN_SHOW_YI:int = 1;
      
      public static const TYPE_ZQ_FULL:int = 2;
      
      public static const TYPE_BAG_FULL:int = 3;
      
      public static const TYPE_CHAR_POINTS:int = 4;
      
      public static const TYPE_HP_PILL_SHORTAGE:int = 5;
      
      public static const TYPE_MP_PILL_SHORTAGE:int = 6;
      
      public static const TYPE_NEW_SKILL:int = 7;
      
      public static const TYPE_SKILL_LEVEL_UP:int = 8;
      
      public static const TYPE_REPAIR_EQUIP:int = 9;
      
      public static const TYPE_PICK_UP:int = 10;
      
      public static const TYPE_ACCEPT_QUEST:int = 11;
      
      public static const TYPE_FINISH_QUEST:int = 12;
      
      public static const TYPE_GET_EQUIP:int = 13;
      
      public static const TYPE_CHENG_MI:int = 14;
      
      public static const TYPE_SHOU_LI_JIAN:int = 15;
      
      public static const TYPE_SHOU_DIVORCE_SUCCEED:int = 16;
      
      public static const TYPE_SHOU_UPDATE_JIEHUN_SUCCEED:int = 17;
      
      public static const INSTANCE_TYPES:Array = [TYPE_LING_JIANG,TYPE_GET_BI_GUAN_SHOW_YI,TYPE_ZQ_FULL,TYPE_BAG_FULL,TYPE_CHAR_POINTS,TYPE_HP_PILL_SHORTAGE,TYPE_MP_PILL_SHORTAGE,TYPE_CHENG_MI,TYPE_REPAIR_EQUIP,TYPE_SHOU_LI_JIAN,TYPE_SHOU_DIVORCE_SUCCEED,TYPE_SHOU_UPDATE_JIEHUN_SUCCEED];
      
      private var contentText:TextField;
      
      private var icon:Sprite;
      
      private var _data:*;
      
      private var equipAnimationF:MovieClip;
      
      private var _type:int = -1;
      
      private var tip:MToolTip;
      
      private var iconBg:Sprite;
      
      private var okBtn:MButton3;
      
      public var index:int;
      
      private var titleText:TextField;
      
      private var zqBtns:Array = [];
      
      private var format:TextFormat;
      
      private var aptitudeIcon:Sprite;
      
      public function MessageTipPane2()
      {
         super();
         this.createUI();
         startDragY = background.height;
         isDrag = true;
      }
      
      private function __onZqBtnClick(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         switch(param1.currentTarget.text)
         {
            case CN.KAITONG_BAMEN:
               API.ui.content.setDOShow(UIConfig.CHAR_WINDOW_F,true);
               if(API.ui.content.charWindow)
               {
                  API.ui.content.charWindow.changeEightDoorTab();
               }
               break;
            case CN.QIANGHUA_EQP:
               API.ui.content.showEquipStrengthWindow();
               break;
            case CN.TISHENG_RENSHU:
               API.ui.content.setDOShow(UIConfig.SKILL_WINDOW_F,true);
         }
         this.onCloseBtnClick(null);
      }
      
      private function createOkBtn(param1:String) : void
      {
         this.okBtn = new MButtonF();
         this.okBtn.text = param1;
         this.okBtn.isScale9Grid = true;
         this.okBtn.addEventListener(MouseEvent.CLICK,this.__onOkClick,false,0,true);
         this.isAutoQuestFun();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:MessageTipPane2Event = new MessageTipPane2Event(MessageTipPane2Event.CLOSE_PANE);
         dispatchEvent(_loc2_);
      }
      
      private function draw() : void
      {
         var _loc2_:* = 0;
         var _loc3_:MButton3 = null;
         if(this._type == TYPE_CHENG_MI)
         {
            background.width = this.contentText.width + 20;
         }
         else
         {
            this.contentText.width = background.width = this.contentText.width + 26;
         }
         var _loc1_:int = 27;
         if(this.titleText)
         {
            if(this.titleText.width > this.contentText.width)
            {
               background.width = this.titleText.width + 20;
            }
            this.titleText.x = background.width - this.titleText.width >> 1;
            this.titleText.y = _loc1_;
            _loc1_ += this.titleText.height + 5;
         }
         if(this.iconBg)
         {
            this.iconBg.x = background.width - this.iconBg.width >> 1;
            this.iconBg.y = _loc1_;
            _loc1_ += this.iconBg.height + 5;
         }
         if(this.aptitudeIcon)
         {
            --this.iconBg.x;
            --this.iconBg.y;
         }
         this.contentText.x = background.width - this.contentText.width >> 1;
         this.contentText.y = _loc1_;
         _loc1_ += this.contentText.height + 5;
         if(this.okBtn)
         {
            this.okBtn.x = background.width - this.okBtn.width >> 1;
            this.okBtn.y = _loc1_;
            _loc1_ += this.okBtn.height + 15;
         }
         if(Boolean(this.zqBtns) && this.zqBtns.length > 0)
         {
            _loc2_ = background.width - this.zqBtns[0].width * this.zqBtns.length - 10 >> 1;
            for each(_loc3_ in this.zqBtns)
            {
               _loc3_.x = _loc2_;
               _loc3_.y = _loc1_;
               _loc2_ += _loc3_.width + 5;
            }
            _loc1_ += this.zqBtns[0].height + 8;
         }
         background.height = _loc1_;
         closeBtn.x = Math.round(background.width - closeBtn.width - 5);
         closeBtn.y = 5;
      }
      
      private function __onOkClick(param1:MouseEvent) : void
      {
         var _loc2_:BiGuanWindowEvent = null;
         var _loc3_:int = 0;
         if(KuaFuManager.getInstance().inKuaFuBattle() && this._type != MessageTipPane2.TYPE_CHENG_MI)
         {
            return;
         }
         switch(this._type)
         {
            case TYPE_LING_JIANG:
               API.ui.content.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
               if(API.ui.content.prizeWindow)
               {
                  API.ui.content.prizeWindow.changeLoginTab(this._data);
               }
               break;
            case TYPE_GET_BI_GUAN_SHOW_YI:
               API.ui.content.showLingquPane();
               _loc2_ = new BiGuanWindowEvent(BiGuanWindowEvent.BIGUAN_GAIN);
               EventManager.dispatchEvent(_loc2_);
               break;
            case TYPE_BAG_FULL:
               API.ui.content.setDOShow(UIConfig.ITEM_WINDOW2_F,true);
               break;
            case TYPE_CHAR_POINTS:
               API.ui.content.setDOShow(UIConfig.CHAR_WINDOW_F,true);
               if(API.ui.content.charWindow)
               {
                  API.ui.content.charWindow.changeCharTab();
               }
               break;
            case TYPE_HP_PILL_SHORTAGE:
            case TYPE_MP_PILL_SHORTAGE:
               API.guajiHandler.isStart = false;
               _loc3_ = API.dataCenter.stats.level > 10 ? 14 : 4;
               if([MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
               {
                  API.player.movementAction = MovementAction.STAND;
               }
               API.characterHandler.MovePlayerToNpc(_loc3_);
               break;
            case TYPE_NEW_SKILL:
               API.ui.content.setDOShow(UIConfig.SKILL_WINDOW_F,true);
               if(API.ui.content.skillWindow)
               {
                  API.ui.content.skillWindow.selectCanStudySkill(int(this._data));
               }
               break;
            case TYPE_SKILL_LEVEL_UP:
               API.ui.content.setDOShow(UIConfig.SKILL_WINDOW_F,true);
               if(API.ui.content.skillWindow)
               {
                  API.ui.content.skillWindow.selectCanUpgradeSkill(int(this._data));
               }
               break;
            case TYPE_REPAIR_EQUIP:
               API.guajiHandler.isStart = false;
               API.targetHandler.toAttackAnemy = false;
               if([MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
               {
                  API.player.movementAction = MovementAction.STAND;
               }
               API.characterHandler.MovePlayerToNpc(31);
               break;
            case TYPE_PICK_UP:
               break;
            case TYPE_ACCEPT_QUEST:
               this._data.gotoQuestPoint();
               API.ui.content.questTrackerWindow.closeGuideTipPane();
               break;
            case TYPE_FINISH_QUEST:
               API.ui.qusetClickText(3,this._data.endNpcId);
               API.ui.content.questTrackerWindow.closeGuideTipPane();
               break;
            case TYPE_GET_EQUIP:
               API.ui.useItem(this._data);
               break;
            case TYPE_CHENG_MI:
               Config.gotoChenMi();
               break;
            case TYPE_SHOU_LI_JIAN:
               API.ui.content.setDOShow(UIConfig.CHAR_WINDOW_F,true);
               if(API.ui.content.charWindow)
               {
                  API.ui.content.charWindow.changeShouLiJianTab();
               }
               break;
            case TYPE_SHOU_DIVORCE_SUCCEED:
            case TYPE_SHOU_UPDATE_JIEHUN_SUCCEED:
               if(API.dataCenter.isPackgeFull)
               {
                  API.client.Friend_requestGetHalfRing(0);
                  break;
               }
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
         }
         this.onCloseBtnClick(null);
      }
      
      private function removeToolTip() : void
      {
         if(this.tip)
         {
            this.tip.removeTip();
            this.tip = null;
         }
      }
      
      private function createUI() : void
      {
         background = new MessageTipPane2_background();
         closeBtn = new MWindowCloseBtnF();
         this.contentText = new TextField();
         this.format = new TextFormat();
         this.format.align = TextFormatAlign.CENTER;
         this.format.leading = 3;
         this.contentText.setTextFormat(this.format);
         this.contentText.defaultTextFormat = this.format;
         this.contentText.autoSize = TextFieldAutoSize.LEFT;
         this.contentText.textColor = 65280;
         this.contentText.filters = BaseUtil.getGlowFilter();
         this.contentText.multiline = true;
         this.contentText.selectable = false;
         this.contentText.mouseWheelEnabled = false;
         addChild(background);
         addChild(closeBtn);
         addChild(this.contentText);
         closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseBtnClick,false,0,true);
      }
      
      private function createIcon() : void
      {
         if(this._data)
         {
            this.iconBg = new MGrid_background();
            this.icon = PicTool.getItemPic(this._data.id,PicTool.ICON);
            if(this.aptitudeIcon)
            {
               if(this.aptitudeIcon.parent)
               {
                  this.aptitudeIcon.parent.removeChild(this.aptitudeIcon);
               }
               this.aptitudeIcon = null;
            }
            if(this.equipAnimationF)
            {
               if(this.equipAnimationF.parent)
               {
                  this.equipAnimationF.parent.removeChild(this.equipAnimationF);
               }
               this.equipAnimationF = null;
            }
            this.icon.x = this.icon.y = 3;
            this.iconBg.addChild(this.icon);
            this.iconBg.addEventListener(MouseEvent.ROLL_OVER,this.updateToolTip,false,0,true);
            addChild(this.iconBg);
            if(this._data.hasOwnProperty("aptitude"))
            {
               this.aptitudeIcon = EquipAptitudeUtil.createAptitudeIconByItem(this._data);
               if(this.aptitudeIcon)
               {
                  this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
                  this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
                  this.iconBg.addChild(this.aptitudeIcon);
               }
               this.equipAnimationF = EquipAptitudeUtil.createEquipAnimationByItem(this._data);
               if(this.equipAnimationF)
               {
                  this.equipAnimationF.x = this.equipAnimationF.y = 3;
                  this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
                  this.iconBg.addChild(this.equipAnimationF);
               }
            }
         }
      }
      
      private function isAutoQuestFun() : void
      {
         if(this._type == TYPE_ACCEPT_QUEST)
         {
            if(CharacterConfig.getInstance().closeCommitQuest == false)
            {
               if(this._data.isLoopQuest() == false)
               {
                  this.visible = false;
                  this.__onOkClick(null);
               }
               else
               {
                  this.visible = true;
                  addChild(this.okBtn);
               }
            }
            else
            {
               this.visible = true;
               addChild(this.okBtn);
            }
         }
         else if(this._type == TYPE_FINISH_QUEST)
         {
            if(CharacterConfig.getInstance().closeCommitQuest == false)
            {
               this.visible = false;
               this.__onOkClick(null);
            }
            else
            {
               this.visible = true;
               addChild(this.okBtn);
            }
         }
         else
         {
            this.visible = true;
            addChild(this.okBtn);
         }
      }
      
      private function createZqBtn(param1:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:MButton3 = null;
         var _loc2_:Array = param1.split(";");
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = new MButtonF();
            _loc4_.text = _loc3_;
            _loc4_.isScale9Grid = true;
            _loc4_.addEventListener(MouseEvent.CLICK,this.__onZqBtnClick,false,0,true);
            addChild(_loc4_);
            this.zqBtns.push(_loc4_);
         }
      }
      
      private function updateToolTip(param1:MouseEvent) : void
      {
         this.removeToolTip();
         this.tip = MToolTipItem.createToolTip(stage,this.iconBg,this._data,API.dataCenter.getEquipedItemById(this._data.id));
      }
      
      private function onQuestDataReady(param1:Event) : void
      {
         var _loc2_:QuestInfoData = this._data as QuestInfoData;
         var _loc3_:Object = CN.DATA[this._type];
         this.createTitleTF(CN.replaceString(_loc3_.title,_loc2_.name));
         this.createOkBtn(_loc3_.btnText);
         if(param1)
         {
            _loc2_.removeEventListener(QuestInfoData.DATA_COMPELETE,this.onQuestDataReady);
            this.draw();
            this.x = Config.STAGE_WIDTH - width;
         }
      }
      
      override protected function onMouseDownHandler(param1:MouseEvent) : void
      {
         DepthManager.bringToTop(this);
         if(param1.target != closeBtn)
         {
            if(mouseY < startDragY && startDragY > 0)
            {
               this.startDrag(false,new Rectangle(0,0,Config.STAGE_WIDTH - this.width,Config.STAGE_HEIGHT - this.height));
            }
            else if(startDragY == 0)
            {
               this.startDrag(false,new Rectangle(0,0,Config.STAGE_WIDTH - this.width,Config.STAGE_HEIGHT - this.height));
            }
         }
         PopUpMananger.stage.addEventListener(MouseEvent.MOUSE_UP,onMouseUpHandler);
      }
      
      public function removeData() : void
      {
         var _loc1_:* = undefined;
         this.removeToolTip();
         while(numChildren > 0)
         {
            _loc1_ = getChildAt(numChildren - 1);
            removeChildAt(numChildren - 1);
            _loc1_ = null;
         }
      }
      
      public function setData(param1:int, param2:* = null) : void
      {
         var _loc3_:QuestInfoData = null;
         if(param1 == TYPE_FINISH_QUEST && !param2)
         {
            return;
         }
         this._type = param1;
         this._data = param2;
         var _loc4_:Object = CN.DATA[param1];
         this.contentText.wordWrap = false;
         switch(param1)
         {
            case TYPE_LING_JIANG:
            case TYPE_GET_BI_GUAN_SHOW_YI:
            case TYPE_BAG_FULL:
            case TYPE_CHAR_POINTS:
            case TYPE_HP_PILL_SHORTAGE:
            case TYPE_MP_PILL_SHORTAGE:
            case TYPE_NEW_SKILL:
            case TYPE_REPAIR_EQUIP:
            case TYPE_PICK_UP:
            case TYPE_SHOU_DIVORCE_SUCCEED:
            case TYPE_SHOU_UPDATE_JIEHUN_SUCCEED:
               this.createTitleTF(_loc4_.title);
               this.contentText.htmlText = _loc4_.content;
               this.createOkBtn(_loc4_.btnText);
               break;
            case TYPE_SKILL_LEVEL_UP:
               this.createTitleTF(_loc4_.title);
               this.contentText.htmlText = _loc4_.content;
               this.createOkBtn(_loc4_.btnText);
               break;
            case TYPE_ZQ_FULL:
               this.createTitleTF(_loc4_.title);
               this.contentText.htmlText = _loc4_.content;
               this.createZqBtn(_loc4_.btnText);
               break;
            case TYPE_ACCEPT_QUEST:
               _loc3_ = this._data as QuestInfoData;
               if(_loc3_.isLoaded)
               {
                  this.onQuestDataReady(null);
                  break;
               }
               _loc3_.addEventListener(QuestInfoData.DATA_COMPELETE,this.onQuestDataReady);
               break;
            case TYPE_FINISH_QUEST:
               this.createTitleTF(CN.replaceString(_loc4_.title,param2.name));
               this.createOkBtn(_loc4_.btnText);
               break;
            case TYPE_GET_EQUIP:
               this.createTitleTF(ItemFactory.getItemNameHtml(param2),EqpData.APTITUDE_COLORS[param2.aptitude]);
               this.createIcon();
               this.contentText.htmlText = _loc4_.content;
               this.createOkBtn(_loc4_.btnText);
               break;
            case TYPE_CHENG_MI:
               this.createTitleTF(_loc4_.title);
               this.contentText.wordWrap = true;
               this.contentText.width = 200;
               this.contentText.htmlText = "<p align=\'center\'><font color=\'#1e90ff\'>" + param2 + "</font></p>";
               this.createOkBtn(_loc4_.btnText);
               break;
            case TYPE_SHOU_LI_JIAN:
               this.createTitleTF(LangUtil.get("MESSAGETIPPANE2_SHOU_LI_JIAN_TITLE"));
               this.contentText.wordWrap = true;
               this.contentText.width = 220;
               this.contentText.htmlText = "<p align=\'center\'><font color=\'#00ff00\'>" + LangUtil.get("MESSAGETIPPANE2_SHOU_LI_JIAN_CONTENT") + "</font></p>";
               this.createOkBtn(LangUtil.get("MESSAGETIPPANE2_SHOU_LI_JIAN_BUTTON_NAME"));
         }
         this.draw();
      }
      
      public function get data() : *
      {
         return this._data;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      private function createTitleTF(param1:String, param2:uint = 16776960) : void
      {
         this.titleText = new TextField();
         this.titleText.setTextFormat(this.format);
         this.titleText.defaultTextFormat = this.format;
         this.titleText.selectable = false;
         this.titleText.filters = BaseUtil.getGlowFilter();
         this.titleText.textColor = param2;
         if(param1.indexOf("<font") != -1)
         {
            this.titleText.htmlText = param1;
         }
         else
         {
            this.titleText.text = param1;
         }
         this.titleText.autoSize = TextFieldAutoSize.LEFT;
         this.titleText.multiline = false;
         this.titleText.wordWrap = false;
         addChild(this.titleText);
      }
   }
}

