package com.mxw.uifl.controls.tower
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.roles.enums.Action;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.scrollBar.SmallScrollBar;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import fl.events.ScrollEvent;
   import flash.display.DisplayObject;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.getTimer;
   
   public class TowerWindow extends MWindow
   {
      
      private static const ACCENT:uint = 16577692;
      
      private static const GOLD:uint = 16773836;
      
      private static const MUTED:uint = 14540253;
      
      private static const TOP_NAME_COLOR_1:uint = 16724787;
      
      private static const TOP_NAME_COLOR_2:uint = 65382;
      
      private static const TOP_NAME_COLOR_3:uint = 8031487;
      
      private static const PODIUM_W:Number = 120;
      
      private static const PODIUM_H:Number = 120;
      
      private static const REWARD_MODE_LEVEL:int = 0;
      
      private static const REWARD_MODE_MILESTONE:int = 1;
      
      private static const MILESTONE_VIEW_H:Number = 200;
      
      private static const MILESTONE_ROW_H:Number = 100;
      
      private static const MILESTONE_ROW_MAX:int = 12;
      
      private static const MILESTONE_CELL_MAX:int = 6;
      
      private static const REWARD_CONTENT_W:Number = 290;
      
      private static const MILESTONE_LIST_W:Number = 274;
      
      private static const MILESTONE_SCROLL_W:Number = 14;
      
      private static const MILESTONE_WHEEL_STEP:Number = 50;
      
      private static const SWITCH_BTN_W:Number = 30;
      
      private static const SWITCH_BTN_H:Number = 100;
      
      private static const SWITCH_BTN_X:Number = 326;
      
      private static const SWITCH_BTN_Y:Number = 390;
      
      private static const MONSTER_PAGE_SIZE:int = 4;
      
      private static const MONSTER_PAGE_BTN_W:Number = 18;
      
      private static const MONSTER_PAGE_BTN_H:Number = 26;
      
      private static const MONSTER_FRAME_X:Number = 22;
      
      private static const MONSTER_FRAME_Y:Number = 130;
      
      private static const MONSTER_FRAME_W:Number = 316;
      
      private static const MONSTER_FRAME_H:Number = 110;
      
      private static const MONSTER_CARD_W:Number = 72;
      
      private static const MONSTER_CARD_H:Number = 94;
      
      private static const MONSTER_CARD_GAP:Number = 6;
      
      private var _levelTitleTf:TextField;
      
      private var _levelNameTf:TextField;
      
      private var _mapNameTf:TextField;
      
      private var _descTf:TextField;
      
      private var _progressTf:TextField;
      
      private var _myRankTf:TextField;
      
      private var _resetTf:TextField;
      
      private var _purchaseCountTf:TextField;
      
      private var _statusTf:TextField;
      
      private var _currencyTf:TextField;
      
      private var _rewardTitleTf:TextField;
      
      private var _monsterHolder:Sprite;
      
      private var _monsterPrevBtn:MPagePreBtnF;
      
      private var _monsterNextBtn:MPageNextBtnF;
      
      private var _monsterAll:Array;
      
      private var _monsterBossId:int = 0;
      
      private var _monsterPage:int = 0;
      
      private var _rewardCells:Array;
      
      private var _challengeBtn:MButton3;
      
      private var _purchaseBtn:MButton3;
      
      private var _recordsBtn:MButton3;
      
      private var _refreshBtn:MButton3;
      
      private var _rewardSwitchBtn:MButton3;
      
      private var _rankRows:Array;
      
      private var _podiumSlots:Array;
      
      private var _milestoneRows:Array;
      
      private var _levelRewardPanel:Sprite;
      
      private var _milestonePanel:Sprite;
      
      private var _milestoneList:Sprite;
      
      private var _milestoneEmptyTf:TextField;
      
      private var _milestoneScrollBar:SmallScrollBar;
      
      private var _milestoneHit:Sprite;
      
      private var _milestoneScroll:Number = 0;
      
      private var _milestoneContentH:Number = 0;
      
      private var _rewardMode:int = REWARD_MODE_LEVEL;
      
      private var _challengeLevel:int = 1;
      
      private var _maxLevel:int = 0;
      
      private var _allCompleted:Boolean = false;
      
      private var _seasonOpen:Boolean = false;
      
      private var _remainingAttempts:int = 0;
      
      private var _maxAttempts:int = 30;
      
      private var _purchasedAttemptsToday:int = 0;
      
      private var _vipPurchaseLimit:int = 0;
      
      private var _purchaseCost:int = 20;
      
      private var _buttonCooldownUntil:int = 0;
      
      private var _lastPanelData:Object;
      
      public function TowerWindow()
      {
         super();
         this._rankRows = [];
         this._rewardCells = [];
         this._podiumSlots = [];
         this._milestoneRows = [];
         this._monsterAll = [];
         this.createUI();
         title = "通天塔·赛季模式";
         this.clearPanel();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage,false,0,true);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.clearPodiumModels();
         this.clearMonsterHeads();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.clearPodiumModels();
         this.clearMonsterHeads();
         super.onCloseBtnClick(param1);
      }
      
      private function createUI() : void
      {
         var left:Sprite = null;
         var right:Sprite = null;
         var rewardPanel:Sprite = null;
         var i:int = 0;
         var cell:SimpleItemCell = null;
         var headerTf:TextField = null;
         background = new MWindow_background();
         background.width = 920;
         background.height = 626;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         var yellow:Sprite = new MYellow_background();
         yellow.width = 908;
         yellow.height = 580;
         yellow.x = 6;
         yellow.y = 39;
         addChild(yellow);
         left = this.createTexturedPanel(360,560);
         left.x = 16;
         left.y = 50;
         addChild(left);
         this.createSectionTitle(left,"当前挑战",20,12,320);
         this._levelTitleTf = this.createTextField(20,48,320,28,18,GOLD,true,TextFormatAlign.CENTER);
         this._levelTitleTf.filters = [new GlowFilter(0,1,3,3,4)];
         left.addChild(this._levelTitleTf);
         this._levelNameTf = this.createTextField(20,78,320,22,14,ACCENT,true,TextFormatAlign.CENTER);
         this._levelNameTf.filters = BaseUtil.getGlowFilter(6824704);
         left.addChild(this._levelNameTf);
         this._mapNameTf = this.createTextField(20,102,320,20,12,MUTED,false,TextFormatAlign.CENTER);
         this._mapNameTf.filters = BaseUtil.getGlowFilter(6824704);
         left.addChild(this._mapNameTf);
         var monsterFrame:Shape = new Shape();
         monsterFrame.graphics.lineStyle(1,4473924);
         monsterFrame.graphics.beginFill(921102,0.65);
         monsterFrame.graphics.drawRoundRect(0,0,MONSTER_FRAME_W,MONSTER_FRAME_H,8,8);
         monsterFrame.graphics.endFill();
         monsterFrame.x = MONSTER_FRAME_X;
         monsterFrame.y = MONSTER_FRAME_Y;
         left.addChild(monsterFrame);
         this._monsterHolder = new Sprite();
         this._monsterHolder.x = MONSTER_FRAME_X;
         this._monsterHolder.y = MONSTER_FRAME_Y;
         this._monsterHolder.scrollRect = new Rectangle(0,0,MONSTER_FRAME_W,MONSTER_FRAME_H);
         left.addChild(this._monsterHolder);
         this._monsterPrevBtn = new MPagePreBtnF();
         this._monsterPrevBtn.isScale9Grid = false;
         this._monsterPrevBtn.width = MONSTER_PAGE_BTN_W;
         this._monsterPrevBtn.height = MONSTER_PAGE_BTN_H;
         this._monsterPrevBtn.x = MONSTER_FRAME_X - 2 - MONSTER_PAGE_BTN_W;
         this._monsterPrevBtn.y = MONSTER_FRAME_Y + (MONSTER_FRAME_H - MONSTER_PAGE_BTN_H) / 2;
         this._monsterPrevBtn.addEventListener(MouseEvent.CLICK,this.onMonsterPrev,false,0,true);
         left.addChild(this._monsterPrevBtn);
         this._monsterNextBtn = new MPageNextBtnF();
         this._monsterNextBtn.isScale9Grid = false;
         this._monsterNextBtn.width = MONSTER_PAGE_BTN_W;
         this._monsterNextBtn.height = MONSTER_PAGE_BTN_H;
         this._monsterNextBtn.x = MONSTER_FRAME_X + MONSTER_FRAME_W + 2;
         this._monsterNextBtn.y = MONSTER_FRAME_Y + (MONSTER_FRAME_H - MONSTER_PAGE_BTN_H) / 2;
         this._monsterNextBtn.addEventListener(MouseEvent.CLICK,this.onMonsterNext,false,0,true);
         left.addChild(this._monsterNextBtn);
         this._monsterPrevBtn.visible = false;
         this._monsterNextBtn.visible = false;
         this._descTf = this.createTextField(20,250,320,56,12,ACCENT,false,TextFormatAlign.LEFT,true);
         this._descTf.filters = BaseUtil.getGlowFilter(6824704);
         left.addChild(this._descTf);
         this._levelRewardPanel = new Sprite();
         left.addChild(this._levelRewardPanel);
         this.createSectionTitle(this._levelRewardPanel,"",20,312,REWARD_CONTENT_W);
         this._rewardTitleTf = this.createTextField(20,314,REWARD_CONTENT_W,24,12,GOLD,true,TextFormatAlign.CENTER);
         this._rewardTitleTf.filters = BaseUtil.getGlowFilter(6824704);
         this._rewardTitleTf.text = "本层奖励";
         this._levelRewardPanel.addChild(this._rewardTitleTf);
         this._currencyTf = this.createTextField(20,348,REWARD_CONTENT_W,20,12,GOLD,false,TextFormatAlign.LEFT);
         this._currencyTf.filters = BaseUtil.getGlowFilter(6824704);
         this._levelRewardPanel.addChild(this._currencyTf);
         rewardPanel = new Sprite();
         rewardPanel.x = 20;
         rewardPanel.y = 374;
         this._levelRewardPanel.addChild(rewardPanel);
         i = 0;
         while(i < 6)
         {
            cell = new SimpleItemCell(true,true);
            cell.x = i * 48;
            cell.y = 0;
            rewardPanel.addChild(cell);
            this._rewardCells.push(cell);
            i++;
         }
         this._progressTf = this.createTextField(20,434,REWARD_CONTENT_W,20,12,ACCENT,false,TextFormatAlign.LEFT);
         this._progressTf.filters = BaseUtil.getGlowFilter(6824704);
         this._levelRewardPanel.addChild(this._progressTf);
         this._myRankTf = this.createTextField(20,456,REWARD_CONTENT_W,20,12,ACCENT,false,TextFormatAlign.LEFT);
         this._myRankTf.filters = BaseUtil.getGlowFilter(6824704);
         this._levelRewardPanel.addChild(this._myRankTf);
         this._statusTf = this.createTextField(20,478,REWARD_CONTENT_W,20,12,16750899,false,TextFormatAlign.LEFT);
         this._statusTf.filters = BaseUtil.getGlowFilter(6824704);
         this._levelRewardPanel.addChild(this._statusTf);
         this._resetTf = this.createTextField(20,500,80,20,12,MUTED,false,TextFormatAlign.LEFT);
         this._resetTf.filters = BaseUtil.getGlowFilter(6824704);
         this._levelRewardPanel.addChild(this._resetTf);
         this._purchaseCountTf = this.createTextField(110,500,170,20,12,MUTED,false,TextFormatAlign.LEFT);
         this._purchaseCountTf.filters = BaseUtil.getGlowFilter(6824704);
         this._levelRewardPanel.addChild(this._purchaseCountTf);
         this._purchaseBtn = this.createActionButton(290,496,45,"购买",this.onClickPurchaseAttempt);
         this._levelRewardPanel.addChild(this._purchaseBtn);
         this._recordsBtn = this.createActionButton(16,526,100,"查看记录",this.onClickRecords);
         this._levelRewardPanel.addChild(this._recordsBtn);
         this._challengeBtn = this.createActionButton(130,526,150,"挑战本层",this.onClickChallenge);
         this._levelRewardPanel.addChild(this._challengeBtn);
         this._milestonePanel = new Sprite();
         this._milestonePanel.visible = false;
         left.addChild(this._milestonePanel);
         this.createSectionTitle(this._milestonePanel,"",20,312,REWARD_CONTENT_W);
         var mileTitleTf:TextField = this.createTextField(20,314,REWARD_CONTENT_W,24,12,GOLD,true,TextFormatAlign.CENTER);
         mileTitleTf.filters = BaseUtil.getGlowFilter(6824704);
         mileTitleTf.text = "累计通关奖励";
         this._milestonePanel.addChild(mileTitleTf);
         this._milestoneHit = new Sprite();
         this._milestoneHit.graphics.beginFill(0,0);
         this._milestoneHit.graphics.drawRect(0,0,REWARD_CONTENT_W,MILESTONE_VIEW_H);
         this._milestoneHit.graphics.endFill();
         this._milestoneHit.x = 20;
         this._milestoneHit.y = 348;
         this._milestoneHit.mouseEnabled = true;
         this._milestonePanel.addChild(this._milestoneHit);
         this._milestoneList = new Sprite();
         this._milestoneList.x = 20;
         this._milestoneList.y = 348;
         this._milestoneList.scrollRect = new Rectangle(0,0,MILESTONE_LIST_W,MILESTONE_VIEW_H);
         this._milestonePanel.addChild(this._milestoneList);
         this._milestoneScrollBar = new SmallScrollBar();
         this._milestoneScrollBar.width = MILESTONE_SCROLL_W;
         this._milestoneScrollBar.height = MILESTONE_VIEW_H;
         this._milestoneScrollBar.x = 20 + MILESTONE_LIST_W + 2;
         this._milestoneScrollBar.y = 348;
         this._milestoneScrollBar.lineScrollSize = MILESTONE_WHEEL_STEP;
         this._milestoneScrollBar.visible = false;
         this._milestoneScrollBar.addEventListener(ScrollEvent.SCROLL,this.onMilestoneScrollBar,false,0,true);
         this._milestonePanel.addChild(this._milestoneScrollBar);
         this._milestoneEmptyTf = this.createTextField(20,420,REWARD_CONTENT_W,40,13,MUTED,false,TextFormatAlign.CENTER);
         this._milestoneEmptyTf.filters = BaseUtil.getGlowFilter(6824704);
         this._milestoneEmptyTf.text = "暂无累计通关奖励";
         this._milestoneEmptyTf.visible = true;
         this._milestonePanel.addChild(this._milestoneEmptyTf);
         this._milestonePanel.mouseEnabled = true;
         this._milestonePanel.mouseChildren = true;
         this._milestonePanel.addEventListener(MouseEvent.MOUSE_WHEEL,this.onMilestoneWheel,false,0,true);
         this._milestoneHit.addEventListener(MouseEvent.MOUSE_WHEEL,this.onMilestoneWheel,false,0,true);
         this._milestoneList.addEventListener(MouseEvent.MOUSE_WHEEL,this.onMilestoneWheel,false,0,true);
         this.createMilestoneRows(this._milestoneList);
         this._rewardSwitchBtn = this.createVerticalActionButton(SWITCH_BTN_X,SWITCH_BTN_Y,SWITCH_BTN_W,SWITCH_BTN_H,"累计奖励",this.onClickRewardSwitch);
         left.addChild(this._rewardSwitchBtn);
         this.applyRewardMode();
         right = this.createTexturedPanel(520,560);
         right.x = 386;
         right.y = 50;
         addChild(right);
         this.createHeader(right,"本赛季通天排行榜",220);
         this._refreshBtn = this.createActionButton(420,14,80,"刷新",this.onClickRefresh);
         right.addChild(this._refreshBtn);
         this.createPodium(right);
         headerTf = this.createRankTextField(20,250,50,20,TextFormatAlign.CENTER);
         headerTf.text = "名次";
         right.addChild(headerTf);
         headerTf = this.createRankTextField(80,250,220,20,TextFormatAlign.CENTER);
         headerTf.text = "玩家名字";
         right.addChild(headerTf);
         headerTf = this.createRankTextField(310,250,70,20,TextFormatAlign.CENTER);
         headerTf.text = "等级";
         right.addChild(headerTf);
         headerTf = this.createRankTextField(390,250,100,20,TextFormatAlign.CENTER);
         headerTf.text = "通天层数";
         right.addChild(headerTf);
         i = 0;
         while(i < 12)
         {
            this.addRankRow(right,278 + i * 22,i);
            i++;
         }
      }
      
      private function createPodium(param1:Sprite) : void
      {
         var baseY:Number = 228;
         var centers:Array = [{
            "x":260,
            "baseH":50,
            "rank":1,
            "color":11119017,
            "nameColor":TOP_NAME_COLOR_1
         },{
            "x":110,
            "baseH":38,
            "rank":2,
            "color":10066329,
            "nameColor":TOP_NAME_COLOR_2
         },{
            "x":410,
            "baseH":30,
            "rank":3,
            "color":8947848,
            "nameColor":TOP_NAME_COLOR_3
         }];
         var i:int = 0;
         var info:Object = null;
         var slot:Object = null;
         var stageShape:Shape = null;
         var stageLabel:TextField = null;
         var nameTf:TextField = null;
         var levelTf:TextField = null;
         var holder:Sprite = null;
         var clip:Sprite = null;
         var nameY:Number = 0;
         while(i < centers.length)
         {
            info = centers[i];
            slot = {};
            slot.rank = info.rank;
            slot.nameColor = info.nameColor;
            stageShape = new Shape();
            stageShape.graphics.lineStyle(1,3355443);
            stageShape.graphics.beginFill(info.color,0.95);
            stageShape.graphics.drawRect(-48,0,96,info.baseH);
            stageShape.graphics.endFill();
            stageShape.graphics.beginFill(info.color + 1118481,0.55);
            stageShape.graphics.moveTo(-48,0);
            stageShape.graphics.lineTo(-36,-10);
            stageShape.graphics.lineTo(36,-10);
            stageShape.graphics.lineTo(48,0);
            stageShape.graphics.endFill();
            stageShape.x = info.x;
            stageShape.y = baseY - info.baseH;
            param1.addChild(stageShape);
            stageLabel = this.createTextField(info.x - 20,baseY - info.baseH + 8,40,22,16,GOLD,true,TextFormatAlign.CENTER);
            stageLabel.text = String(info.rank);
            stageLabel.filters = [new GlowFilter(0,1,3,3,4)];
            param1.addChild(stageLabel);
            levelTf = this.createTextField(info.x - 60,baseY + 1,120,16,11,MUTED,false,TextFormatAlign.CENTER);
            levelTf.filters = BaseUtil.getGlowFilter(6824704);
            levelTf.text = "";
            param1.addChild(levelTf);
            holder = new Sprite();
            holder.x = info.x - PODIUM_W / 2;
            holder.y = baseY - info.baseH - PODIUM_H;
            param1.addChild(holder);
            clip = new Sprite();
            clip.scrollRect = new Rectangle(0,0,PODIUM_W,PODIUM_H);
            holder.addChild(clip);
            nameY = holder.y - 16;
            nameTf = this.createTextField(info.x - 60,nameY,120,18,12,info.nameColor,true,TextFormatAlign.CENTER);
            nameTf.filters = [new GlowFilter(0,1,2,2,6)];
            nameTf.text = "虚位以待";
            param1.addChild(nameTf);
            slot.stage = stageShape;
            slot.stageLabel = stageLabel;
            slot.nameTf = nameTf;
            slot.levelTf = levelTf;
            slot.holder = holder;
            slot.clip = clip;
            slot.model = null;
            this._podiumSlots.push(slot);
            i++;
         }
      }
      
      private function addRankRow(param1:Sprite, param2:Number, param3:int) : void
      {
         var bg:Shape = new Shape();
         bg.graphics.beginFill(param3 % 2 == 0 ? 1513239 : 921102,0.35);
         bg.graphics.drawRect(0,0,480,20);
         bg.graphics.endFill();
         bg.x = 16;
         bg.y = param2;
         param1.addChild(bg);
         var rankTf:TextField = this.createRankTextField(20,param2 + 2,50,16,TextFormatAlign.CENTER);
         var nameTf:TextField = this.createRankTextField(80,param2 + 2,220,16,TextFormatAlign.CENTER);
         var levelTf:TextField = this.createRankTextField(310,param2 + 2,70,16,TextFormatAlign.CENTER);
         var towerTf:TextField = this.createRankTextField(390,param2 + 2,100,16,TextFormatAlign.CENTER);
         param1.addChild(rankTf);
         param1.addChild(nameTf);
         param1.addChild(levelTf);
         param1.addChild(towerTf);
         this._rankRows.push({
            "rankTf":rankTf,
            "nameTf":nameTf,
            "levelTf":levelTf,
            "towerTf":towerTf
         });
      }
      
      private function createTexturedPanel(param1:Number, param2:Number, param3:uint = 1315860) : Sprite
      {
         var panel:Sprite = new Sprite();
         panel.graphics.lineStyle(2,2236962);
         panel.graphics.beginFill(param3,0.9);
         panel.graphics.drawRect(0,0,param1,param2);
         panel.graphics.endFill();
         panel.graphics.lineStyle(1,3355443,0.5);
         panel.graphics.moveTo(8,8);
         panel.graphics.lineTo(param1 - 8,8);
         panel.graphics.moveTo(8,param2 - 8);
         panel.graphics.lineTo(param1 - 8,param2 - 8);
         return panel;
      }
      
      private function createHeader(param1:Sprite, param2:String, param3:Number) : void
      {
         var bar:Shape = new Shape();
         bar.graphics.lineStyle(2,2236962);
         bar.graphics.beginFill(1644825);
         bar.graphics.drawRect(0,0,param3,32);
         bar.graphics.endFill();
         bar.x = int((param1.width - param3) / 2);
         bar.y = 12;
         param1.addChild(bar);
         var tf:TextField = this.createTextField(bar.x,15,param3,24,13,GOLD,true,TextFormatAlign.CENTER);
         tf.text = param2;
         param1.addChild(tf);
      }
      
      private function createSectionTitle(param1:Sprite, param2:String, param3:Number, param4:Number, param5:Number) : void
      {
         var bar:Shape = new Shape();
         bar.graphics.lineStyle(1,3355443);
         bar.graphics.beginFill(2171169);
         bar.graphics.drawRect(0,0,param5,26);
         bar.graphics.endFill();
         bar.x = param3;
         bar.y = param4;
         param1.addChild(bar);
         var tf:TextField = this.createTextField(param3,param4 + 2,param5,24,12,GOLD,true,TextFormatAlign.CENTER);
         tf.text = param2;
         param1.addChild(tf);
      }
      
      private function createActionButton(param1:Number, param2:Number, param3:Number, param4:String, param5:Function) : MButton3
      {
         var btn:MButton3 = BaseUtil.getButton(param4,param5);
         btn.isScale9Grid = false;
         btn.width = param3;
         btn.x = param1;
         btn.y = param2;
         return btn;
      }
      
      private function createSmallButton(param1:Number, param2:Number, param3:Number, param4:String, param5:String, param6:Function) : MButton3
      {
         var btn:MButton3 = BaseUtil.getButton(param4,param6);
         btn.isScale9Grid = false;
         btn.width = param3;
         btn.x = param1;
         btn.y = param2;
         btn.name = param5;
         return btn;
      }
      
      private function createMilestoneRows(param1:Sprite) : void
      {
         var i:int = 0;
         var rowY:Number = 0;
         var nameTf:TextField = null;
         var currencyTf:TextField = null;
         var btn:MButton3 = null;
         var cells:Array = null;
         var cell:SimpleItemCell = null;
         var divider:Shape = null;
         var j:int = 0;
         var rowW:Number = MILESTONE_LIST_W;
         while(i < MILESTONE_ROW_MAX)
         {
            rowY = i * MILESTONE_ROW_H;
            nameTf = this.createTextField(4,rowY + 2,rowW - 70,18,12,GOLD,true,TextFormatAlign.LEFT);
            nameTf.filters = BaseUtil.getGlowFilter(6824704);
            nameTf.text = "";
            nameTf.visible = false;
            param1.addChild(nameTf);
            btn = this.createSmallButton(rowW - 62,rowY + 2,58,"未达","milestone_" + i,this.onClickMilestone);
            btn.visible = false;
            param1.addChild(btn);
            currencyTf = this.createTextField(4,rowY + 24,rowW - 8,18,12,GOLD,false,TextFormatAlign.LEFT);
            currencyTf.filters = BaseUtil.getGlowFilter(6824704);
            currencyTf.text = "";
            currencyTf.visible = false;
            param1.addChild(currencyTf);
            cells = [];
            j = 0;
            while(j < MILESTONE_CELL_MAX)
            {
               cell = new SimpleItemCell(true,true);
               cell.x = 4 + j * 46;
               cell.y = rowY + 46;
               cell.scaleX = cell.scaleY = 0.85;
               cell.visible = false;
               param1.addChild(cell);
               cells.push(cell);
               j++;
            }
            divider = new Shape();
            divider.graphics.lineStyle(1,4473924,0.85);
            divider.graphics.moveTo(2,rowY + MILESTONE_ROW_H - 2);
            divider.graphics.lineTo(rowW - 2,rowY + MILESTONE_ROW_H - 2);
            divider.visible = false;
            param1.addChild(divider);
            this._milestoneRows.push({
               "nameTf":nameTf,
               "currencyTf":currencyTf,
               "btn":btn,
               "cells":cells,
               "divider":divider,
               "requiredLevel":0
            });
            i++;
         }
         this._milestoneContentH = MILESTONE_ROW_MAX * MILESTONE_ROW_H;
      }
      
      private function applyRewardMode() : void
      {
         var isLevel:Boolean = this._rewardMode == REWARD_MODE_LEVEL;
         if(this._levelRewardPanel)
         {
            this._levelRewardPanel.visible = isLevel;
         }
         if(this._milestonePanel)
         {
            this._milestonePanel.visible = !isLevel;
         }
         if(this._rewardSwitchBtn)
         {
            this.setVerticalButtonText(this._rewardSwitchBtn,isLevel ? "累计奖励" : "本层奖励",SWITCH_BTN_W,SWITCH_BTN_H);
         }
         if(!isLevel && this._lastPanelData)
         {
            this.setMilestones(this._lastPanelData.milestones as Array);
         }
      }
      
      private function toVerticalText(param1:String) : String
      {
         var s:String = param1 ? param1 : "";
         var out:String = "";
         var i:int = 0;
         while(i < s.length)
         {
            if(i > 0)
            {
               out += "\n";
            }
            out += s.charAt(i);
            i++;
         }
         return out;
      }
      
      private function createVerticalActionButton(param1:Number, param2:Number, param3:Number, param4:Number, param5:String, param6:Function) : MButton3
      {
         var btn:MButton3 = BaseUtil.getButton("",param6);
         btn.isScale9Grid = false;
         btn.x = param1;
         btn.y = param2;
         if(btn.tf)
         {
            btn.tf.multiline = true;
            btn.tf.wordWrap = false;
         }
         this.setVerticalButtonText(btn,param5,param3,param4);
         btn.addEventListener(Event.ENTER_FRAME,this.onVerticalSwitchLayoutFrame,false,0,true);
         return btn;
      }
      
      private function onVerticalSwitchLayoutFrame(param1:Event) : void
      {
         if(this._rewardSwitchBtn)
         {
            this._rewardSwitchBtn.removeEventListener(Event.ENTER_FRAME,this.onVerticalSwitchLayoutFrame);
            this.forceButtonSkinSize(this._rewardSwitchBtn,SWITCH_BTN_W,SWITCH_BTN_H);
            this.layoutVerticalButtonText(this._rewardSwitchBtn,SWITCH_BTN_W,SWITCH_BTN_H);
         }
      }
      
      private function setVerticalButtonText(param1:MButton3, param2:String, param3:Number, param4:Number) : void
      {
         if(!param1)
         {
            return;
         }
         if(param1.tf)
         {
            param1.tf.multiline = true;
            param1.tf.wordWrap = false;
            param1.tf.autoSize = TextFieldAutoSize.LEFT;
         }
         param1.text = this.toVerticalText(param2);
         param1.width = param3;
         param1.height = param4;
         this.forceButtonSkinSize(param1,param3,param4);
         this.layoutVerticalButtonText(param1,param3,param4);
      }
      
      private function forceButtonSkinSize(param1:MButton3, param2:Number, param3:Number) : void
      {
         if(!param1)
         {
            return;
         }
         if(param1.upSkin)
         {
            param1.upSkin.width = param2;
            param1.upSkin.height = param3;
         }
         if(param1.selectedUpSkin)
         {
            param1.selectedUpSkin.width = param2;
            param1.selectedUpSkin.height = param3;
         }
         param1.graphics.clear();
         param1.graphics.beginFill(0,0);
         param1.graphics.drawRect(0,0,param2,param3);
         param1.graphics.endFill();
      }
      
      private function layoutVerticalButtonText(param1:MButton3, param2:Number, param3:Number) : void
      {
         if(!param1 || !param1.tf)
         {
            return;
         }
         param1.tf.x = Math.max(0,(param2 - param1.tf.width) * 0.5);
         param1.tf.y = Math.max(0,(param3 - param1.tf.height) * 0.5);
      }
      
      override public function setLocationCenter(param1:Boolean = true, param2:Boolean = true) : void
      {
         var w:Number = background ? background.width : width;
         var h:Number = background ? background.height : height;
         if(w <= 0)
         {
            w = 920;
         }
         if(h <= 0)
         {
            h = 626;
         }
         if(param1)
         {
            x = Math.round((Config.STAGE_WIDTH - w) * 0.5);
         }
         if(param2)
         {
            y = Math.round((Config.STAGE_HEIGHT - h) * 0.5);
         }
      }
      
      private function createRankTextField(param1:Number, param2:Number, param3:Number, param4:Number, param5:String) : TextField
      {
         var tf:TextField = this.createTextField(param1,param2,param3,param4,12,ACCENT,false,param5);
         tf.filters = BaseUtil.getGlowFilter(6824704);
         return tf;
      }
      
      private function createTextField(param1:Number, param2:Number, param3:Number, param4:Number, param5:int = 12, param6:uint = 16777215, param7:Boolean = false, param8:String = "left", param9:Boolean = false) : TextField
      {
         var format:TextFormat = new TextFormat();
         format.size = param5;
         format.color = param6;
         format.bold = param7;
         format.align = param8;
         format.font = LangUtil.get("COMMON_FONT");
         var tf:TextField = new TextField();
         tf.defaultTextFormat = format;
         tf.setTextFormat(format);
         tf.x = param1;
         tf.y = param2;
         tf.width = param3;
         tf.height = param4;
         tf.mouseEnabled = false;
         tf.selectable = false;
         tf.multiline = param9;
         tf.wordWrap = param9;
         if(!param9)
         {
            tf.autoSize = TextFieldAutoSize.NONE;
         }
         return tf;
      }
      
      private function onClickChallenge(param1:MouseEvent) : void
      {
         if(getTimer() < this._buttonCooldownUntil)
         {
            return;
         }
         if(this._allCompleted)
         {
            API.ui.addNotice("本赛季通天塔已全部通关");
            return;
         }
         if(!this._seasonOpen)
         {
            API.ui.addNotice("当前不在通天塔赛季开放时间");
            return;
         }
         if(this._remainingAttempts <= 0)
         {
            API.ui.addNotice("通天塔挑战次数不足");
            return;
         }
         if(this._challengeLevel <= 0)
         {
            return;
         }
         this._buttonCooldownUntil = getTimer() + 1500;
         API.client.requestTowerChallenge(this._challengeLevel);
         this.closeTowerWindow();
      }
      
      private function onClickPurchaseAttempt(param1:MouseEvent) : void
      {
         if(getTimer() < this._buttonCooldownUntil)
         {
            return;
         }
         if(!this._seasonOpen)
         {
            API.ui.addNotice("当前不在通天塔赛季开放时间");
            return;
         }
         if(this._allCompleted)
         {
            API.ui.addNotice("本赛季通天塔已全部通关，无需增加次数");
            return;
         }
         if(this._remainingAttempts >= this._maxAttempts)
         {
            API.ui.addNotice("挑战次数已达上限 " + this._maxAttempts + " 次");
            return;
         }
         if(this._vipPurchaseLimit <= 0)
         {
            API.ui.addNotice("达到VIP1后才可购买挑战次数");
            return;
         }
         if(this._purchasedAttemptsToday >= this._vipPurchaseLimit)
         {
            API.ui.addNotice("今日VIP购买次数已用完");
            return;
         }
         this._buttonCooldownUntil = getTimer() + 800;
         API.client.requestTowerPurchaseAttempt();
      }
      
      private function onClickRecords(param1:MouseEvent) : void
      {
         if(getTimer() < this._buttonCooldownUntil)
         {
            return;
         }
         this._buttonCooldownUntil = getTimer() + 800;
         API.client.requestTowerRecords();
      }
      
      private function closeTowerWindow() : void
      {
         try
         {
            if(API.ui && API.ui.content)
            {
               API.ui.content.setDOShow(UIConfig.TOWER_WINDOW,false);
            }
         }
         catch(error:Error)
         {
         }
         this.clearPodiumModels();
         this.clearMonsterHeads();
      }
      
      private function onClickRefresh(param1:MouseEvent) : void
      {
         if(getTimer() < this._buttonCooldownUntil)
         {
            return;
         }
         this._buttonCooldownUntil = getTimer() + 800;
         API.client.requestTowerPanel();
      }
      
      private function onClickRewardSwitch(param1:MouseEvent) : void
      {
         this._rewardMode = this._rewardMode == REWARD_MODE_LEVEL ? REWARD_MODE_MILESTONE : REWARD_MODE_LEVEL;
         if(this._rewardMode == REWARD_MODE_MILESTONE)
         {
            this._milestoneScroll = 0;
            this.applyMilestoneScroll();
         }
         this.applyRewardMode();
      }
      
      private function onClickMilestone(param1:MouseEvent) : void
      {
         var btn:MButton3 = param1.currentTarget as MButton3;
         var requiredLevel:int = 0;
         var i:int = 0;
         var row:Object = null;
         if(getTimer() < this._buttonCooldownUntil)
         {
            return;
         }
         if(!btn)
         {
            return;
         }
         i = 0;
         while(i < this._milestoneRows.length)
         {
            row = this._milestoneRows[i];
            if(row.btn == btn)
            {
               requiredLevel = int(row.requiredLevel);
               break;
            }
            i++;
         }
         if(requiredLevel <= 0)
         {
            return;
         }
         this._buttonCooldownUntil = getTimer() + 1000;
         API.client.requestTowerClaimMilestone(requiredLevel);
      }
      
      private function onMilestoneWheel(param1:MouseEvent) : void
      {
         var maxScroll:Number = Math.max(0,this._milestoneContentH - MILESTONE_VIEW_H);
         if(maxScroll <= 0)
         {
            return;
         }
         this._milestoneScroll -= param1.delta * MILESTONE_WHEEL_STEP;
         if(this._milestoneScroll < 0)
         {
            this._milestoneScroll = 0;
         }
         if(this._milestoneScroll > maxScroll)
         {
            this._milestoneScroll = maxScroll;
         }
         this.applyMilestoneScroll();
         param1.stopPropagation();
      }
      
      private function onMilestoneScrollBar(param1:ScrollEvent) : void
      {
         if(!this._milestoneScrollBar)
         {
            return;
         }
         this._milestoneScroll = this._milestoneScrollBar.scrollPosition;
         this.applyMilestoneScroll(false);
      }
      
      private function applyMilestoneScroll(param1:Boolean = true) : void
      {
         var maxScroll:Number = 0;
         if(!this._milestoneList)
         {
            return;
         }
         maxScroll = Math.max(0,this._milestoneContentH - MILESTONE_VIEW_H);
         if(this._milestoneScroll < 0)
         {
            this._milestoneScroll = 0;
         }
         if(this._milestoneScroll > maxScroll)
         {
            this._milestoneScroll = maxScroll;
         }
         this._milestoneList.x = 20;
         this._milestoneList.y = 348;
         this._milestoneList.scrollRect = new Rectangle(0,this._milestoneScroll,MILESTONE_LIST_W,MILESTONE_VIEW_H);
         if(param1 && this._milestoneScrollBar)
         {
            this._milestoneScrollBar.scrollPosition = this._milestoneScroll;
         }
      }
      
      private function updateMilestoneScrollBar() : void
      {
         var maxScroll:Number = Math.max(0,this._milestoneContentH - MILESTONE_VIEW_H);
         if(!this._milestoneScrollBar)
         {
            return;
         }
         if(maxScroll <= 0)
         {
            this._milestoneScrollBar.visible = false;
            this._milestoneScrollBar.setScrollProperties(MILESTONE_VIEW_H,0,0,MILESTONE_WHEEL_STEP);
            this._milestoneScroll = 0;
            this.applyMilestoneScroll();
            return;
         }
         this._milestoneScrollBar.visible = true;
         this._milestoneScrollBar.setScrollProperties(MILESTONE_VIEW_H,0,maxScroll,MILESTONE_WHEEL_STEP);
         this._milestoneScrollBar.scrollPosition = this._milestoneScroll;
         this._milestoneScrollBar.validateNow();
      }
      
      public function setData(param1:Object) : void
      {
         if(!param1)
         {
            this.clearPanel();
            return;
         }
         this._lastPanelData = param1;
         this._maxLevel = int(param1.maxLevel);
         this._challengeLevel = int(param1.challengeLevel);
         this._allCompleted = Boolean(param1.allCompleted);
         this._seasonOpen = Boolean(param1.seasonOpen);
         this._remainingAttempts = int(param1.remainingAttempts);
         this._maxAttempts = int(param1.maxAttempts);
         this._purchasedAttemptsToday = int(param1.purchasedAttemptsToday);
         this._vipPurchaseLimit = int(param1.vipPurchaseLimit);
         this._purchaseCost = int(param1.purchaseCost);
         var progressMax:int = int(param1.progressMaxLevel);
         this._progressTf.text = "本赛季进度：已通关 " + progressMax + " / " + this._maxLevel + " 层";
         var myRank:int = int(param1.myRank);
         this._myRankTf.text = "我的排名：" + (myRank > 0 ? myRank : "未上榜");
         var level:Object = param1.level;
         if(level)
         {
            this._levelTitleTf.text = "第 " + level.level + " 层";
            this._levelNameTf.text = level.name ? level.name : "";
            this._mapNameTf.text = "地图：" + (level.mapName ? level.mapName : "");
            this._descTf.text = "赛季：" + (param1.seasonRange ? param1.seasonRange : "-") + "\n" + (level.description ? level.description : "");
            this.setMonsters(level.monsters,int(level.bossId));
            this.setRewards(level.reward);
         }
         this._statusTf.text = this.formatPrevClearTime(progressMax,int(param1.prevLevelBestMs));
         this._resetTf.text = "次数：" + this._remainingAttempts + "/" + this._maxAttempts;
         this._purchaseCountTf.text = "购买次数(" + this._purchaseCost + "元宝/次)：" + this._purchasedAttemptsToday + "/" + this._vipPurchaseLimit;
         this._purchaseBtn.text = "购买";
         this._purchaseBtn.enabled = this._seasonOpen && !this._allCompleted && this._vipPurchaseLimit > 0 && this._purchasedAttemptsToday < this._vipPurchaseLimit && this._remainingAttempts < this._maxAttempts;
         if(this._allCompleted)
         {
            this._challengeBtn.text = "已通关";
            this._challengeBtn.enabled = false;
         }
         else if(!this._seasonOpen)
         {
            this._challengeBtn.text = "赛季未开放";
            this._challengeBtn.enabled = false;
         }
         else if(this._remainingAttempts <= 0)
         {
            this._challengeBtn.text = "次数不足";
            this._challengeBtn.enabled = false;
         }
         else
         {
            this._challengeBtn.text = "挑战第" + this._challengeLevel + "层";
            this._challengeBtn.enabled = true;
         }
         var miles:Array = null;
         if(param1.milestones is Array)
         {
            miles = param1.milestones as Array;
         }
         else
         {
            miles = [];
         }
         this.setMilestones(miles);
         this.setRankings(param1.rankings as Array);
         this.applyRewardMode();
      }
      
      private function clearPanel() : void
      {
         this._levelTitleTf.text = "第 - 层";
         this._levelNameTf.text = "加载中...";
         this._mapNameTf.text = "地图：-";
         this._descTf.text = "";
         this._progressTf.text = "本赛季进度：-";
         this._myRankTf.text = "我的排名：-";
         this._resetTf.text = "次数：-/30";
         this._purchaseCountTf.text = "购买次数(20元宝/次)：-/-";
         this._statusTf.text = "上层通关用时：暂无";
         this._currencyTf.text = "";
         this._monsterAll = [];
         this._monsterPage = 0;
         this._monsterBossId = 0;
         this.clearMonsterHeads();
         this.updateMonsterPageButtons(1);
         this.clearRewards();
         this.setMilestones([]);
         this.setRankings([]);
         this._challengeBtn.enabled = false;
         this._challengeBtn.text = "挑战本层";
         this._purchaseBtn.enabled = false;
         this._purchaseBtn.text = "购买";
         this._rewardMode = REWARD_MODE_LEVEL;
         this.applyRewardMode();
      }
      
      private function setMonsters(param1:Array, param2:int) : void
      {
         var i:int = 0;
         var m:Object = null;
         var list:Array = param1 ? param1 : [];
         var display:Array = [];
         this._monsterBossId = param2;
         this._monsterPage = 0;
         this._monsterAll = [];
         i = 0;
         while(i < list.length)
         {
            m = list[i];
            if(m && (Boolean(m.isBoss) || int(m.mobId) == param2))
            {
               display.unshift(m);
            }
            else if(m)
            {
               display.push(m);
            }
            i++;
         }
         if(display.length == 0 && param2 > 0)
         {
            display.push({
               "mobId":param2,
               "name":"",
               "isBoss":true
            });
         }
         this._monsterAll = display;
         this.renderMonsterPage();
      }
      
      private function onMonsterPrev(param1:MouseEvent) : void
      {
         if(this._monsterPage <= 0)
         {
            return;
         }
         --this._monsterPage;
         this.renderMonsterPage();
      }
      
      private function onMonsterNext(param1:MouseEvent) : void
      {
         var pageCount:int = this.getMonsterPageCount();
         if(this._monsterPage + 1 >= pageCount)
         {
            return;
         }
         ++this._monsterPage;
         this.renderMonsterPage();
      }
      
      private function getMonsterPageCount() : int
      {
         var total:int = this._monsterAll ? this._monsterAll.length : 0;
         if(total <= 0)
         {
            return 1;
         }
         return int(Math.ceil(total / MONSTER_PAGE_SIZE));
      }
      
      private function renderMonsterPage() : void
      {
         var i:int = 0;
         var m:Object = null;
         var box:Sprite = null;
         var frame:Shape = null;
         var head:PortraitHead = null;
         var nameTf:TextField = null;
         var bossMark:TextField = null;
         var pageItems:Array = [];
         var total:int = this._monsterAll ? this._monsterAll.length : 0;
         var pageCount:int = this.getMonsterPageCount();
         var start:int = 0;
         var end:int = 0;
         var totalW:Number = 0;
         var startX:Number = 0;
         var ring:Shape = null;
         if(this._monsterPage < 0)
         {
            this._monsterPage = 0;
         }
         if(this._monsterPage >= pageCount)
         {
            this._monsterPage = pageCount - 1;
         }
         start = this._monsterPage * MONSTER_PAGE_SIZE;
         end = Math.min(total,start + MONSTER_PAGE_SIZE);
         i = start;
         while(i < end)
         {
            pageItems.push(this._monsterAll[i]);
            i++;
         }
         this.clearMonsterHeads();
         totalW = pageItems.length * MONSTER_CARD_W + Math.max(0,pageItems.length - 1) * MONSTER_CARD_GAP;
         startX = Math.max(0,(MONSTER_FRAME_W - totalW) / 2);
         i = 0;
         while(i < pageItems.length)
         {
            m = pageItems[i];
            box = new Sprite();
            box.x = startX + i * (MONSTER_CARD_W + MONSTER_CARD_GAP);
            box.y = int((MONSTER_FRAME_H - MONSTER_CARD_H) / 2);
            frame = new Shape();
            frame.graphics.lineStyle(1,Boolean(m.isBoss) || int(m.mobId) == this._monsterBossId ? 13395456 : 4473924);
            frame.graphics.beginFill(Boolean(m.isBoss) || int(m.mobId) == this._monsterBossId ? 3342336 : 1118481,0.55);
            frame.graphics.drawRoundRect(0,0,MONSTER_CARD_W,MONSTER_CARD_H,6,6);
            frame.graphics.endFill();
            box.addChild(frame);
            head = new PortraitHead(true,56,56,PortraitHead.TYPE_MONSTER);
            head.skin = int(m.mobId);
            head.x = MONSTER_CARD_W / 2;
            head.y = 40;
            box.addChild(head);
            ring = new Shape();
            ring.graphics.lineStyle(2,Boolean(m.isBoss) || int(m.mobId) == this._monsterBossId ? 16763904 : 10066329,1);
            ring.graphics.drawCircle(MONSTER_CARD_W / 2,40,29);
            box.addChild(ring);
            nameTf = this.createTextField(0,72,MONSTER_CARD_W,18,12,ACCENT,false,TextFormatAlign.CENTER);
            nameTf.filters = BaseUtil.getGlowFilter(6824704);
            nameTf.text = this.resolveMonsterName(m);
            box.addChild(nameTf);
            if(Boolean(m.isBoss) || int(m.mobId) == this._monsterBossId)
            {
               bossMark = this.createTextField(0,2,MONSTER_CARD_W,16,10,TOP_NAME_COLOR_1,true,TextFormatAlign.CENTER);
               bossMark.filters = [new GlowFilter(0,1,2,2,4)];
               bossMark.text = "BOSS";
               box.addChild(bossMark);
            }
            this._monsterHolder.addChild(box);
            i++;
         }
         this.updateMonsterPageButtons(pageCount);
      }
      
      private function updateMonsterPageButtons(param1:int) : void
      {
         var multi:Boolean = param1 > 1;
         if(this._monsterPrevBtn)
         {
            this._monsterPrevBtn.visible = multi;
            this._monsterPrevBtn.enabled = this._monsterPage > 0;
         }
         if(this._monsterNextBtn)
         {
            this._monsterNextBtn.visible = multi;
            this._monsterNextBtn.enabled = this._monsterPage + 1 < param1;
         }
      }
      
      private function resolveMonsterName(param1:Object) : String
      {
         var name:String = param1 && param1.name ? String(param1.name) : "";
         if(name && name.length > 0)
         {
            return name.length > 5 ? name.substr(0,5) : name;
         }
         try
         {
            name = StringTool.getMobString(int(param1.mobId));
         }
         catch(error:Error)
         {
            name = "";
         }
         if(!name || name.length == 0)
         {
            name = String(param1.mobId);
         }
         return name.length > 5 ? name.substr(0,5) : name;
      }
      
      private function clearMonsterHeads() : void
      {
         var child:DisplayObject = null;
         if(!this._monsterHolder)
         {
            return;
         }
         while(this._monsterHolder.numChildren > 0)
         {
            child = this._monsterHolder.removeChildAt(0);
            child = null;
         }
      }
      
      private function setRewards(param1:Object) : void
      {
         var parts:Array = [];
         var items:Array = null;
         var i:int = 0;
         var cell:SimpleItemCell = null;
         var itemObj:Object = null;
         var itemData:ItemData = null;
         this.clearRewards();
         if(!param1)
         {
            this._currencyTf.text = "金币 0  |  精华 0  |  经验 0";
            return;
         }
         if(Number(param1.gold) > 0)
         {
            parts.push("金币 " + this.formatNumber(Number(param1.gold)));
         }
         if(int(param1.zq) > 0)
         {
            parts.push("精华 " + int(param1.zq));
         }
         if(Number(param1.exp) > 0)
         {
            parts.push("经验 " + this.formatNumber(Number(param1.exp)));
         }
         this._currencyTf.text = parts.length > 0 ? parts.join("  |  ") : "金币 0  |  精华 0  |  经验 0";
         items = param1.items as Array;
         i = 0;
         for(; i < this._rewardCells.length; i++)
         {
            cell = this._rewardCells[i];
            cell.itemData = null;
            if(cell.countLabel)
            {
               cell.countLabel.text = " ";
            }
            if(items && i < items.length)
            {
               itemObj = items[i];
               try
               {
                  itemData = ItemFactory.createSingleItem(int(itemObj.itemId));
                  itemData.count = int(itemObj.count);
                  itemData.canTrade = int(itemObj.bind) != 1;
                  cell.itemData = itemData;
                  if(cell.countLabel)
                  {
                     cell.countLabel.text = itemData.count > 1 ? String(itemData.count) : " ";
                  }
               }
               catch(error:Error)
               {
                  cell.itemData = null;
                  continue;
               }
            }
         }
      }
      
      private function clearRewards() : void
      {
         var i:int = 0;
         var cell:SimpleItemCell = null;
         i = 0;
         while(i < this._rewardCells.length)
         {
            cell = this._rewardCells[i];
            cell.itemData = null;
            if(cell.countLabel)
            {
               cell.countLabel.text = " ";
            }
            i++;
         }
      }
      
      private function setMilestones(param1:Array) : void
      {
         var list:Array = param1 ? param1 : [];
         var i:int = 0;
         var row:Object = null;
         var data:Object = null;
         var j:int = 0;
         var cell:SimpleItemCell = null;
         var items:Array = null;
         var itemObj:Object = null;
         var itemData:ItemData = null;
         var visibleCount:int = 0;
         var currencyParts:Array = null;
         while(i < this._milestoneRows.length)
         {
            row = this._milestoneRows[i];
            data = i < list.length ? list[i] : null;
            row.requiredLevel = 0;
            row.nameTf.text = "";
            row.nameTf.visible = false;
            if(row.currencyTf)
            {
               row.currencyTf.text = "";
               row.currencyTf.visible = false;
            }
            if(row.divider)
            {
               row.divider.visible = false;
            }
            row.btn.visible = false;
            row.btn.enabled = false;
            j = 0;
            while(j < row.cells.length)
            {
               cell = row.cells[j];
               cell.itemData = null;
               cell.visible = false;
               if(cell.countLabel)
               {
                  cell.countLabel.text = " ";
               }
               j++;
            }
            if(data)
            {
               visibleCount++;
               row.nameTf.visible = true;
               row.requiredLevel = int(data.requiredLevel);
               row.nameTf.text = data.name ? data.name : "通关" + data.requiredLevel + "层";
               currencyParts = [];
               if(Number(data.gold) > 0)
               {
                  currencyParts.push("金币 " + this.formatNumber(Number(data.gold)));
               }
               if(int(data.zq) > 0)
               {
                  currencyParts.push("精华 " + int(data.zq));
               }
               if(Number(data.exp) > 0)
               {
                  currencyParts.push("经验 " + this.formatNumber(Number(data.exp)));
               }
               if(row.currencyTf)
               {
                  row.currencyTf.text = currencyParts.length > 0 ? currencyParts.join("  |  ") : "金币 0  |  精华 0  |  经验 0";
                  row.currencyTf.visible = true;
               }
               items = data.items as Array;
               j = 0;
               for(; j < row.cells.length; j++)
               {
                  cell = row.cells[j];
                  cell.visible = true;
                  if(items && j < items.length)
                  {
                     itemObj = items[j];
                     try
                     {
                        itemData = ItemFactory.createSingleItem(int(itemObj.itemId));
                        itemData.count = int(itemObj.count);
                        itemData.canTrade = int(itemObj.bind) != 1;
                        cell.itemData = itemData;
                        if(cell.countLabel)
                        {
                           cell.countLabel.text = itemData.count > 1 ? String(itemData.count) : " ";
                        }
                     }
                     catch(error:Error)
                     {
                        cell.itemData = null;
                        if(cell.countLabel)
                        {
                           cell.countLabel.text = " ";
                        }
                        continue;
                     }
                  }
               }
               row.btn.visible = true;
               if(Boolean(data.claimed))
               {
                  row.btn.text = "已领";
                  row.btn.enabled = false;
               }
               else if(Boolean(data.canClaim))
               {
                  row.btn.text = "领取";
                  row.btn.enabled = true;
               }
               else
               {
                  row.btn.text = "未达";
                  row.btn.enabled = false;
               }
               if(row.divider)
               {
                  row.divider.visible = true;
               }
            }
            i++;
         }
         if(this._milestoneEmptyTf)
         {
            this._milestoneEmptyTf.visible = visibleCount <= 0;
            this._milestoneEmptyTf.text = visibleCount <= 0 ? "暂无累计通关奖励" : "";
         }
         if(this._milestoneList)
         {
            this._milestoneList.visible = visibleCount > 0;
         }
         this._milestoneContentH = Math.max(visibleCount * MILESTONE_ROW_H,0);
         this._milestoneScroll = 0;
         this.updateMilestoneScrollBar();
         this.applyMilestoneScroll();
      }
      
      private function setRankings(param1:Array) : void
      {
         var list:Array = param1 ? param1 : [];
         var i:int = 0;
         var row:Object = null;
         var data:Object = null;
         var textList:Array = [];
         var topMap:Object = {};
         i = 0;
         while(i < list.length)
         {
            data = list[i];
            if(data)
            {
               if(int(data.rank) >= 1 && int(data.rank) <= 3)
               {
                  topMap[int(data.rank)] = data;
               }
               else if(int(data.rank) > 3)
               {
                  textList.push(data);
               }
            }
            i++;
         }
         this.setPodium(topMap);
         i = 0;
         while(i < this._rankRows.length)
         {
            row = this._rankRows[i];
            data = i < textList.length ? textList[i] : null;
            if(data)
            {
               row.rankTf.text = String(data.rank);
               row.nameTf.text = data.name ? data.name : "-";
               row.levelTf.text = String(data.level);
               row.towerTf.text = String(data.towerLevel);
               row.rankTf.textColor = ACCENT;
               if(int(data.rank) == 1)
               {
                  row.nameTf.textColor = TOP_NAME_COLOR_1;
               }
               else if(int(data.rank) == 2)
               {
                  row.nameTf.textColor = TOP_NAME_COLOR_2;
               }
               else if(int(data.rank) == 3)
               {
                  row.nameTf.textColor = TOP_NAME_COLOR_3;
               }
               else
               {
                  row.nameTf.textColor = ACCENT;
               }
               row.levelTf.textColor = ACCENT;
               row.towerTf.textColor = ACCENT;
            }
            else
            {
               row.rankTf.text = String(i + 4);
               row.nameTf.text = "虚位以待";
               row.levelTf.text = "-";
               row.towerTf.text = "-";
               row.rankTf.textColor = MUTED;
               row.nameTf.textColor = MUTED;
               row.levelTf.textColor = MUTED;
               row.towerTf.textColor = MUTED;
            }
            i++;
         }
      }
      
      private function setPodium(param1:Object) : void
      {
         var i:int = 0;
         var slot:Object = null;
         var data:Object = null;
         this.clearPodiumModels();
         i = 0;
         while(i < this._podiumSlots.length)
         {
            slot = this._podiumSlots[i];
            data = param1 && param1[slot.rank] ? param1[slot.rank] : null;
            if(data)
            {
               slot.nameTf.text = data.name ? data.name : "未知";
               slot.nameTf.textColor = slot.nameColor;
               slot.levelTf.text = "Lv." + data.level + "  " + data.towerLevel + "层";
               slot.model = this.createPlayerModel(data);
               if(slot.model)
               {
                  slot.model.x = PODIUM_W / 2;
                  slot.model.y = PODIUM_H;
                  slot.clip.addChild(slot.model);
               }
            }
            else
            {
               slot.nameTf.text = "虚位以待";
               slot.nameTf.textColor = MUTED;
               slot.levelTf.text = "";
            }
            i++;
         }
      }
      
      private function createPlayerModel(param1:Object) : CharacterSprite
      {
         var sprite:CharacterSprite = null;
         var faceId:int = 0;
         try
         {
            faceId = int(param1.face);
            if(faceId <= 0)
            {
               return null;
            }
            if(API.characterHandler)
            {
               sprite = API.characterHandler.getCharAliveLookJustFace(faceId) as CharacterSprite;
            }
            if(!sprite)
            {
               sprite = new CharacterSprite();
               sprite.clearEquip();
               sprite.face = faceId;
               sprite.setAction(Action.stand);
               sprite.render();
               sprite.play();
            }
            sprite.addEventListener(Event.ADDED_TO_STAGE,this.onModelAdded,false,0,true);
            sprite.addEventListener(Event.REMOVED_FROM_STAGE,this.onModelRemoved,false,0,true);
            return sprite;
         }
         catch(error:Error)
         {
         }
         return null;
      }
      
      private function onModelAdded(param1:Event) : void
      {
         var model:CharacterSprite = param1.currentTarget as CharacterSprite;
         if(model && API.customHander)
         {
            API.customHander.addTick(model);
         }
      }
      
      private function onModelRemoved(param1:Event) : void
      {
         var model:CharacterSprite = param1.currentTarget as CharacterSprite;
         if(model && API.customHander)
         {
            API.customHander.removeTick(model);
         }
      }
      
      private function clearPodiumModels() : void
      {
         var i:int = 0;
         var slot:Object = null;
         var model:CharacterSprite = null;
         i = 0;
         while(i < this._podiumSlots.length)
         {
            slot = this._podiumSlots[i];
            model = slot.model as CharacterSprite;
            if(model)
            {
               try
               {
                  model.removeEventListener(Event.ADDED_TO_STAGE,this.onModelAdded);
                  model.removeEventListener(Event.REMOVED_FROM_STAGE,this.onModelRemoved);
                  if(API.customHander)
                  {
                     API.customHander.removeTick(model);
                  }
               }
               catch(error:Error)
               {
               }
               if(model.parent)
               {
                  model.parent.removeChild(model);
               }
               slot.model = null;
            }
            if(slot.clip)
            {
               while(slot.clip.numChildren > 0)
               {
                  slot.clip.removeChildAt(0);
               }
            }
            i++;
         }
      }
      
      private function pad2(param1:int) : String
      {
         return (param1 < 10 ? "0" : "") + param1;
      }
      
      private function formatPrevClearTime(progressMax:int, bestMs:int) : String
      {
         if(progressMax <= 0 || bestMs <= 0)
         {
            return "上层通关用时：暂无";
         }
         return "上层通关用时：" + this.formatHms(int(bestMs / 1000));
      }
      
      private function formatHms(totalSec:int) : String
      {
         if(totalSec < 0)
         {
            totalSec = 0;
         }
         var h:int = int(totalSec / 3600);
         var m:int = int(totalSec % 3600 / 60);
         var s:int = totalSec % 60;
         return this.pad2(h) + ":" + this.pad2(m) + ":" + this.pad2(s);
      }
      
      private function formatNumber(param1:Number) : String
      {
         var n:int = int(param1);
         var s:String = String(n);
         var result:String = "";
         var count:int = 0;
         var i:int = s.length - 1;
         while(i >= 0)
         {
            result = s.charAt(i) + result;
            if(++count % 3 == 0 && i > 0)
            {
               result = "," + result;
            }
            i--;
         }
         return result;
      }
   }
}

