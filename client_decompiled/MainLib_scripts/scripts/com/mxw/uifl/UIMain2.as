package com.mxw.uifl
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.managers.DepthManager;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.GeneralInternalLoading;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.auction.AuctionLotInfo;
   import com.mxw.data.cashshop.CashItemInfo;
   import com.mxw.data.equip.EquipInlayInfo;
   import com.mxw.data.equip.EquipPlusInfo;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoItem;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.npc.NPCTalkCmdType;
   import com.mxw.game.world.handlers.WaiGuaHandler;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.uifl.api.IUIMain;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MRadioBtn;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.biguan.XianfaViewBar;
   import com.mxw.uifl.biguan.XiuxingViewBar;
   import com.mxw.uifl.chat.NoticeMidWindow;
   import com.mxw.uifl.chat.NoticePnl;
   import com.mxw.uifl.chat.ScrolledAnnouncePane;
   import com.mxw.uifl.controls.BuffPane;
   import com.mxw.uifl.controls.ButtonsWindow;
   import com.mxw.uifl.controls.CharactorInfoPane;
   import com.mxw.uifl.controls.ChatPane;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.controls.CuePane;
   import com.mxw.uifl.controls.DestroyWindow;
   import com.mxw.uifl.controls.DetailsWindow;
   import com.mxw.uifl.controls.GuideTipPane;
   import com.mxw.uifl.controls.ItemWindow2;
   import com.mxw.uifl.controls.KeyboardFrame;
   import com.mxw.uifl.controls.LianZhanMC;
   import com.mxw.uifl.controls.MapNamePane;
   import com.mxw.uifl.controls.MessageTipPane;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.PopupTipPane;
   import com.mxw.uifl.controls.QuestDialog;
   import com.mxw.uifl.controls.QuestItemHandWindow;
   import com.mxw.uifl.controls.QuestTrackerWindow;
   import com.mxw.uifl.controls.QuickSaleWindow;
   import com.mxw.uifl.controls.RefreshWindow;
   import com.mxw.uifl.controls.ReliveWindow;
   import com.mxw.uifl.controls.ShopWindow2;
   import com.mxw.uifl.controls.ShowShenQiPvpTime;
   import com.mxw.uifl.controls.StorageWindow2;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.TreasureBoxWindow;
   import com.mxw.uifl.controls.WeishoulaixiWindow;
   import com.mxw.uifl.controls.activityTask.ActivityTaskWindow;
   import com.mxw.uifl.controls.activitytmp.GuoQingLiBaoWindow;
   import com.mxw.uifl.controls.auction.AuctionBidWindow;
   import com.mxw.uifl.controls.bounty.BountySearchWindow;
   import com.mxw.uifl.controls.bounty.BountyTrackerWindow;
   import com.mxw.uifl.controls.bounty.BountyWindow;
   import com.mxw.uifl.controls.char.CharOtherJinmaiWindow;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.copy.BailianWindow;
   import com.mxw.uifl.controls.copy.CopyWindow;
   import com.mxw.uifl.controls.copy.SingleModeCopyWindow;
   import com.mxw.uifl.controls.copy.XiuLianWindow;
   import com.mxw.uifl.controls.equip.EquipConvertWindow;
   import com.mxw.uifl.controls.equip.EquipManager;
   import com.mxw.uifl.controls.equip.YellowEquipLianZhiWindow;
   import com.mxw.uifl.controls.familly.FamillyBossPrizeTip;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.friends.FriendWindow2;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.controls.husong.HuSongQuestWindow;
   import com.mxw.uifl.controls.jingMai.JingMaiSource;
   import com.mxw.uifl.controls.juedou.JueDouManager;
   import com.mxw.uifl.controls.juedou.JueDouWindow;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.menu.MenuPane;
   import com.mxw.uifl.controls.muyedazhan.ZhanDouInfoWindow;
   import com.mxw.uifl.controls.prize.PrizeViewBar;
   import com.mxw.uifl.controls.renJu.RenJuDuiHuanWindow;
   import com.mxw.uifl.controls.renJu.RenJuKaiGuangWindow;
   import com.mxw.uifl.controls.smallMap.SmallMapWindow;
   import com.mxw.uifl.controls.spousal.ProposalWindowController;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import com.mxw.uifl.controls.success.SuccessWindow;
   import com.mxw.uifl.controls.tower.TowerChallengeHud;
   import com.mxw.uifl.controls.tower.TowerRecordsWindow;
   import com.mxw.uifl.controls.tower.TowerWindow;
   import com.mxw.uifl.controls.troop.TroopHPPane;
   import com.mxw.uifl.controls.troop.UpdateHunjieWindowController;
   import com.mxw.uifl.controls.washPoint.WashPointWindow;
   import com.mxw.uifl.controls.worldBoss.WorldBossWindow;
   import com.mxw.uifl.controls.worldMap.WorldMap2;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import com.mxw.uifl.events.ItemEvent;
   import com.mxw.uifl.events.MapNamePaneEvent;
   import com.mxw.uifl.events.MenuEvent;
   import com.mxw.uifl.events.MessageTipPane2Event;
   import com.mxw.uifl.events.UIMainEvent;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import com.mxw.uifl.uiManage.CueManage;
   import com.mxw.uifl.uiManage.FriendChatManage;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.system.System;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.ui.Mouse;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import gs.TweenLite;
   
   public class UIMain2 extends Sprite implements IUIMain
   {
      
      private var mapNamePane:MapNamePane;
      
      public var questBtn:MButton3;
      
      private var messageTipPane2s:Array = [];
      
      private var shownMessageTipPane2Types:Object = {};
      
      private var _isShowTipNoMPItems:Boolean = true;
      
      private var _swapWindow:UIWindow;
      
      private var _swapCellA:SimpleItemCell;
      
      private var _swapCellB:SimpleItemCell;
      
      private var _worldBossWindowClass:Class = WorldBossWindow;
      
      private var _swapDataA:ItemData;
      
      private var _swapDataB:ItemData;
      
      private var _swapIconA:Sprite;
      
      private var _swapIconB:Sprite;
      
      private var _swapCountLabel:MGlowLabel;
      
      private var _swapAttrFieldA:TextField;
      
      private var _swapAttrFieldB:TextField;
      
      private var _swapSpecialMode:Boolean = false;
      
      private var _swapCharA:CharacterSprite;
      
      private var _swapCharB:CharacterSprite;
      
      private var _swapBtn:MButton3;
      
      private var _swapAnimating:Boolean = false;
      
      private var _swapAnimTimer:Timer;
      
      private var _swapMaskLayer:Sprite;
      
      private var _swapLoadingBar:GeneralInternalLoading;
      
      private var _swapEffectLayer:Sprite;
      
      private var _jobTransferWindow:UIWindow;
      
      private var _jobTransferDesc:TextField;
      
      private var _jobTransferCostLabel:MGlowLabel;
      
      private var _jobTransferCards:Array = [];
      
      private var _jobTransferPendingJob:int = 0;
      
      private var _vipSweepWindow:UIWindow;
      
      private var _vipSweepStartBtn:MButton3;
      
      private var _vipSweepPveBtn:MButton3;
      
      private var _vipSweepTitleLabel:MGlowLabel;
      
      private var _vipSweepTipLabel:MGlowLabel;
      
      private var _vipSweepTabButtons:Array = [];
      
      private var _vipSweepTabIds:Array = [];
      
      private var _vipSweepCurrentTabBtn:MRadioBtn;
      
      private var _vipSweepResultPane:ScrollPane;
      
      private var _vipSweepResultContainer:Sprite;
      
      private var _vipSweepProgressBg:Shape;
      
      private var _vipSweepProgressFill:Shape;
      
      private var _vipSweepProgressLine:Sprite;
      
      private var _vipSweepQueue:Array = [];
      
      private var _vipSweepProgressTimer:Timer;
      
      private var _vipSweepProgressIndex:int = 0;
      
      private var _vipSweepRewardData:Object;
      
      private var _xiuLianWindow:XiuLianWindow;
      
      private var _towerChallengeHud:TowerChallengeHud;
      
      public var noticePnl:NoticePnl;
      
      public var cuePane:CuePane;
      
      private var upLevelGuideTipPane:GuideTipPane;
      
      private var transparentSprite2:Sprite;
      
      private var _popupTipData:Object;
      
      private var windows:Array = [];
      
      public var destroyWindow:DestroyWindow;
      
      private var isComplete:Boolean = false;
      
      public var _itemFrame:ItemWindow2;
      
      public var copyBtn:MButton3;
      
      public var rightBtn:MButton3;
      
      public var charactorInfoPane:CharactorInfoPane;
      
      private var transparentSprite:Sprite;
      
      private var questDialog:QuestDialog;
      
      public var clearBtn:MButton3;
      
      public var detailsWindow:DetailsWindow;
      
      public var leftBtn:MButton3;
      
      public var topActivityHideBtn:MButton3;
      
      public var topActivityShowBtn:MButton3;
      
      private var getEquipTips:Array = [];
      
      public var chatPane:ChatPane;
      
      private var _recentReports:Array;
      
      private var playMoreTf:TextField;
      
      public var questLog:TextField;
      
      public var smallMapWindow:SmallMapWindow = null;
      
      private var _lianzhanMC:LianZhanMC;
      
      public var famillyManager:FamillyManager;
      
      public var menuPane:MenuPane;
      
      public var buffPanel:BuffPane;
      
      public var questTrackerWindow:QuestTrackerWindow;
      
      public var bountyTrackerWindow:BountyTrackerWindow;
      
      private var prizeFirstLoingData:Array;
      
      private var _unitsHeight:int = 20;
      
      private var popupTipTime:Timer;
      
      public var scrolledAnnouncePane:ScrolledAnnouncePane;
      
      private var tmpSkillIcons:Array;
      
      public var messageTipContainer:Sprite;
      
      private var _windowMap:Dictionary = new Dictionary(true);
      
      private var dragManager:DragManager;
      
      private var _gameInited:Boolean = false;
      
      private var _isShowTipNoHPItems:Boolean = true;
      
      private var _isTopActivityCollapsed:Boolean = false;
      
      private var buttonWindowState:Boolean;
      
      public function UIMain2()
      {
         super();
         mouseEnabled = false;
         this.init();
      }
      
      public function deleteTwoWindow(param1:String, param2:String) : void
      {
         var _loc3_:MWindow = this._windowMap[param1];
         var _loc4_:MWindow = this._windowMap[param2];
         if(_loc3_)
         {
            _loc3_.subWindow = null;
         }
         if(_loc4_)
         {
            _loc4_.subWindow = null;
         }
         this.setDOShow(param1,false);
         this.setDOShow(param2,false);
      }
      
      public function showKuiSuShengJie(param1:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.EQUIPJINJIE_WINDOW,UIConfig.ITEM_WINDOW2_F);
         if(this.kuaiSuShengJieWindow)
         {
            this.kuaiSuShengJieWindow.setData(param1);
         }
      }
      
      public function showUpdateHunjieWindow() : void
      {
         this.setDOShow(UIConfig.UPDATE_HUNJIE_WINDOW,true);
      }
      
      public function get pkPane() : *
      {
         return this._windowMap[UIConfig.PKPane];
      }
      
      private function removeTransparentSprite2() : void
      {
         if(this.transparentSprite2)
         {
            removeChild(this.transparentSprite2);
            this.transparentSprite2 = null;
         }
      }
      
      private function addQuestTrackerWindow() : void
      {
         var _loc3_:MessageTipPane2 = null;
         var _loc1_:int = getChildIndex(this.chatPane) - 1;
         var _loc2_:Array = [];
         for each(_loc3_ in this.messageTipPane2s)
         {
            if(Boolean(_loc3_) && contains(_loc3_))
            {
               _loc2_.push(getChildIndex(_loc3_));
            }
         }
         if(_loc2_.length > 0)
         {
            _loc2_.sort(Array.NUMERIC);
            _loc1_ = _loc2_[0] - 1;
         }
         addChildAt(this.questTrackerWindow,_loc1_);
         addChildAt(this.bountyTrackerWindow,_loc1_ + 1);
      }
      
      private function positionBountyTrackerWindow(param1:Event = null) : void
      {
         if(!this.bountyTrackerWindow || !this.questTrackerWindow)
         {
            return;
         }
         this.bountyTrackerWindow.x = Config.STAGE_WIDTH - this.bountyTrackerWindow.width;
         this.bountyTrackerWindow.y = this.questTrackerWindow.y + this.questTrackerWindow.height + 5;
      }
      
      public function get changeChannelFrame() : *
      {
         return this._windowMap[UIConfig.CHANNEL_LIST_WINDOW];
      }
      
      public function showReliveWindow(param1:int, param2:int) : void
      {
         ReliveWindow.showReliveWindow(param1,param2);
      }
      
      public function startSingleMode(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         this.setDOShow(UIConfig.SINGLE_MODECOPY_WINDOW_F,true);
         this.singleModeCopyWindow.x = 20;
         this.singleModeCopyWindow.y = this.charactorInfoPane.y + this.charactorInfoPane.height;
         this.singleModeCopyWindow.setData(param1,param2,param4,param5,param3);
      }
      
      public function startTowerChallengeHud(level:int, bestMs:int, prepareSec:int = 0) : void
      {
         var hud:TowerChallengeHud = this.ensureTowerChallengeHud();
         hud.x = 20;
         hud.y = this.charactorInfoPane ? this.charactorInfoPane.y + this.charactorInfoPane.height : 80;
         if(hud.parent != this)
         {
            addChild(hud);
         }
         else
         {
            setChildIndex(hud,numChildren - 1);
         }
         hud.startChallenge(level,bestMs,prepareSec);
      }
      
      public function showTowerClearResult(level:int, elapsedMs:int, bestMs:int, canContinue:Boolean, nextLevel:int) : void
      {
         var hud:TowerChallengeHud = this.ensureTowerChallengeHud();
         hud.x = 20;
         hud.y = this.charactorInfoPane ? this.charactorInfoPane.y + this.charactorInfoPane.height : 80;
         if(hud.parent != this)
         {
            addChild(hud);
         }
         hud.showClearResult(level,elapsedMs,bestMs,canContinue,nextLevel);
      }
      
      public function hideTowerChallengeHud() : void
      {
         if(this._towerChallengeHud)
         {
            this._towerChallengeHud.hideHud();
         }
      }
      
      private function ensureTowerChallengeHud() : TowerChallengeHud
      {
         if(!this._towerChallengeHud)
         {
            this._towerChallengeHud = new TowerChallengeHud();
         }
         return this._towerChallengeHud;
      }
      
      public function showExchageShopWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.EXCHAGE_SHOP_WINDOW);
      }
      
      public function showEquipConvertWindow() : void
      {
         var _loc1_:EquipConvertWindow = null;
         var _loc2_:Number = Number(NaN);
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.equipConvertWindow != null && contains(this.equipConvertWindow))
         {
            this.equipConvertWindow.onCloseBtnClick(null);
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         _loc1_ = new EquipConvertWindow();
         _loc1_.windowName = UIConfig.EQUIP_CONVERT_WINDOW;
         this._windowMap[UIConfig.EQUIP_CONVERT_WINDOW] = _loc1_;
         this.setDOShow2(this._itemFrame,true);
         _loc1_ = this.equipConvertWindow;
         if(_loc1_ == null)
         {
            return;
         }
         this._itemFrame.subWindow = _loc1_;
         _loc1_.parentWindow = this._itemFrame;
         _loc2_ = (Config.STAGE_WIDTH - _loc1_.width - this._itemFrame.width - 1) / 2;
         _loc1_.x = _loc2_ > 0 ? _loc2_ : 0;
         _loc1_.y = (Config.STAGE_HEIGHT - _loc1_.height) / 2;
         this._itemFrame.x = _loc1_.x + _loc1_.width + 1;
         this._itemFrame.y = _loc1_.y;
         this.setDOShow2(_loc1_,true);
         _loc1_.showView();
      }
      
      public function showXiuLianWindow() : void
      {
         if(this._xiuLianWindow == null)
         {
            this._xiuLianWindow = new XiuLianWindow();
            this._xiuLianWindow.windowName = UIConfig.XIULIAN_WINDOW;
            this._windowMap[UIConfig.XIULIAN_WINDOW] = this._xiuLianWindow;
         }
         if(!contains(this._xiuLianWindow))
         {
            addChild(this._xiuLianWindow);
         }
         DepthManager.bringToTop(this._xiuLianWindow,numChildren - 1);
      }
      
      public function hideXiuLianWindow() : void
      {
         if(this._xiuLianWindow != null && contains(this._xiuLianWindow))
         {
            removeChild(this._xiuLianWindow);
         }
      }
      
      public function showTransformCardSwapWindow() : void
      {
         this.showTransformCardSwapWindowByMode(false);
      }
      
      public function showTransformCardSpecialSwapWindow() : void
      {
         this.showTransformCardSwapWindowByMode(true);
      }
      
      private function showTransformCardSwapWindowByMode(param1:Boolean) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         if(this._swapWindow != null && contains(this._swapWindow))
         {
            _loc2_ = this._swapSpecialMode == param1;
            this.clearSwapWindow();
            removeChild(this._swapWindow);
            if(_loc2_)
            {
               return;
            }
         }
         this._swapSpecialMode = param1;
         this.setDOShow2(this._itemFrame,true);
         _loc3_ = this._swapSpecialMode ? 495 : 395;
         this._swapWindow = new UIWindow(420,_loc3_,true);
         this._swapWindow.title = this._swapSpecialMode ? "变身卡特性属性互换" : "变身卡属性互换";
         var descLabel:MGlowLabel = new MGlowLabel();
         descLabel.color = UIConfig.UI_GREEN;
         descLabel.text = this._swapSpecialMode ? "放入两张变身卡，只交换特性属性，其他属性保持不变" : "放入两张变身卡，交换基础属性和附加属性";
         descLabel.setSize(390,20);
         descLabel.align = "center";
         descLabel.setPosition(15,42);
         this._swapWindow.addChild(descLabel);
         var line1:Shape = new Shape();
         line1.graphics.beginFill(UIConfig.UI_ORANGE,0.5);
         line1.graphics.drawRect(0,0,390,1);
         line1.graphics.endFill();
         line1.x = 15;
         line1.y = 64;
         this._swapWindow.addChild(line1);
         var labelA:MGlowLabel = new MGlowLabel();
         labelA.color = UIConfig.UI_ORANGE;
         labelA.text = "请放入变身卡A";
         labelA.setSize(120,20);
         labelA.align = "center";
         labelA.setPosition(65,72);
         this._swapWindow.addChild(labelA);
         this._swapCellA = new SimpleItemCell(false);
         this._swapCellA.x = 103;
         this._swapCellA.y = 95;
         this._swapCellA.dropItemFun = this.onSwapDropA;
         this._swapCellA.nameField.text = "放入";
         this._swapCellA.doubleClickEnabled = true;
         this._swapCellA.addEventListener(MouseEvent.DOUBLE_CLICK,this.onSwapCellADblClick);
         this._swapWindow.addChild(this._swapCellA);
         var labelB:MGlowLabel = new MGlowLabel();
         labelB.color = UIConfig.UI_ORANGE;
         labelB.text = "请放入变身卡B";
         labelB.setSize(120,20);
         labelB.align = "center";
         labelB.setPosition(235,72);
         this._swapWindow.addChild(labelB);
         this._swapCellB = new SimpleItemCell(false);
         this._swapCellB.x = 273;
         this._swapCellB.y = 95;
         this._swapCellB.dropItemFun = this.onSwapDropB;
         this._swapCellB.nameField.text = "放入";
         this._swapCellB.doubleClickEnabled = true;
         this._swapCellB.addEventListener(MouseEvent.DOUBLE_CLICK,this.onSwapCellBDblClick);
         this._swapWindow.addChild(this._swapCellB);
         this._swapIconA = new Sprite();
         this._swapIconA.x = 85;
         this._swapIconA.y = 145;
         this._swapIconA.scrollRect = new Rectangle(0,0,130,160);
         this._swapWindow.addChild(this._swapIconA);
         this._swapIconB = new Sprite();
         this._swapIconB.x = 255;
         this._swapIconB.y = 145;
         this._swapIconB.scrollRect = new Rectangle(0,0,130,160);
         this._swapWindow.addChild(this._swapIconB);
         var _loc4_:int = 310;
         if(this._swapSpecialMode)
         {
            var specialLabelA:MGlowLabel = new MGlowLabel();
            specialLabelA.color = UIConfig.UI_ORANGE;
            specialLabelA.text = "A卡特性属性";
            specialLabelA.setSize(170,20);
            specialLabelA.align = "center";
            specialLabelA.setPosition(20,300);
            this._swapWindow.addChild(specialLabelA);
            var specialLabelB:MGlowLabel = new MGlowLabel();
            specialLabelB.color = UIConfig.UI_ORANGE;
            specialLabelB.text = "B卡特性属性";
            specialLabelB.setSize(170,20);
            specialLabelB.align = "center";
            specialLabelB.setPosition(230,300);
            this._swapWindow.addChild(specialLabelB);
            this._swapAttrFieldA = this.createSwapAttrField(20,322,170,80);
            this._swapAttrFieldB = this.createSwapAttrField(230,322,170,80);
            this._swapWindow.addChild(this._swapAttrFieldA);
            this._swapWindow.addChild(this._swapAttrFieldB);
            this.updateSwapSpecialAttrFields();
            _loc4_ = 410;
         }
         else
         {
            this._swapAttrFieldA = null;
            this._swapAttrFieldB = null;
         }
         var line2:Shape = new Shape();
         line2.graphics.beginFill(UIConfig.UI_ORANGE,0.5);
         line2.graphics.drawRect(0,0,390,1);
         line2.graphics.endFill();
         line2.x = 15;
         line2.y = _loc4_;
         this._swapWindow.addChild(line2);
         var costCell:SimpleItemCell = new SimpleItemCell(false);
         costCell.x = 15;
         costCell.y = _loc4_ + 6;
         costCell.itemData = ItemFactory.createSingleItem(16000555);
         costCell.nameField.visible = false;
         this._swapWindow.addChild(costCell);
         this._swapCountLabel = new MGlowLabel();
         this._swapCountLabel.setSize(340,20);
         this._swapCountLabel.align = "left";
         this._swapCountLabel.setPosition(60,_loc4_ + 20);
         this._swapWindow.addChild(this._swapCountLabel);
         this.updateSwapCostCount();
         this._swapBtn = BaseUtil.getButton("确认交换");
         this._swapBtn.isScale9Grid = false;
         this._swapBtn.width = UIConfig.btn_width_six;
         this._swapBtn.x = (420 - this._swapBtn.width) / 2;
         this._swapBtn.y = _loc3_ - this._swapBtn.height - UIConfig.BORDER_GAP;
         this._swapBtn.addEventListener(MouseEvent.CLICK,this.onSwapBtnClick);
         this._swapWindow.addChild(this._swapBtn);
         this.createSwapAnimationUi(_loc4_);
         this._swapWindow.x = (Config.STAGE_WIDTH - 420 - 275 - 10) / 2;
         this._swapWindow.y = (Config.STAGE_HEIGHT - _loc3_) / 2;
         this._itemFrame.x = this._swapWindow.x + 420 + 10;
         this._itemFrame.y = this._swapWindow.y;
         this._swapDataA = null;
         this._swapDataB = null;
         this._swapCharA = null;
         this._swapCharB = null;
         addChild(this._swapWindow);
      }
      
      private function createSwapAttrField(param1:int, param2:int, param3:int, param4:int) : TextField
      {
         var _loc5_:TextField = new TextField();
         _loc5_.x = param1;
         _loc5_.y = param2;
         _loc5_.width = param3;
         _loc5_.height = param4;
         _loc5_.multiline = true;
         _loc5_.wordWrap = true;
         _loc5_.mouseEnabled = false;
         _loc5_.selectable = false;
         _loc5_.defaultTextFormat = new TextFormat("SimSun",12,16777215);
         _loc5_.htmlText = "<font color=\'#999999\'>放入变身卡后显示特性属性</font>";
         return _loc5_;
      }
      
      private function getSwapAttrName(param1:int) : String
      {
         var _loc2_:int = ItemFactory.SUB_ATTR_TYPES.indexOf(param1);
         if(_loc2_ >= 0)
         {
            return ItemFactory.SUB_ATTR_TYPE_NAMES[_loc2_];
         }
         return "属性" + param1;
      }
      
      private function getSwapSpecialEffectDesc(param1:int) : String
      {
         if(param1 == 1)
         {
            return "攻击时回复自身2%血量";
         }
         if(param1 == 2)
         {
            return "2%概率提升10%防御5秒";
         }
         if(param1 == 3)
         {
            return "2%概率提升10%攻击5秒";
         }
         return "";
      }
      
      private function buildSwapSpecialAttrHtml(param1:EqpData) : String
      {
         var _loc2_:Object = null;
         var _loc3_:String = "";
         var _loc4_:String = null;
         var _loc5_:int = 0;
         if(param1 == null)
         {
            return "<font color=\'#999999\'>放入变身卡后显示特性属性</font>";
         }
         if((!param1.specialAttrList || param1.specialAttrList.length == 0) && param1.specialEffectType <= 0 && param1.afterimageFlag <= 0)
         {
            return "<font color=\'#ffffff\'>无特性属性</font>";
         }
         if(param1.specialAttrList)
         {
            for each(_loc2_ in param1.specialAttrList)
            {
               _loc4_ = this.getSwapAttrName(_loc2_.subAttrType);
               _loc3_ += "<font color=\'#ffffff\'>" + _loc4_ + "：</font><font color=\'#00ff00\'>+" + _loc2_.subArrtValue;
               if(_loc5_ < 4 && _loc2_.subArrtValue > 0)
               {
                  _loc3_ += "%";
               }
               _loc3_ += "</font><br/>";
               _loc5_++;
            }
         }
         _loc4_ = this.getSwapSpecialEffectDesc(param1.specialEffectType);
         if(_loc4_ != "")
         {
            _loc3_ += "<font color=\'#ff9100\'>传说特性：</font><font color=\'#ffffff\'>" + _loc4_ + "</font><br/>";
         }
         if(param1.afterimageFlag > 0)
         {
            _loc3_ += "<font color=\'#ff9100\'>残影显现!(特殊效果)</font>";
         }
         return _loc3_ == "" ? "<font color=\'#ffffff\'>无特性属性</font>" : _loc3_;
      }
      
      private function updateSwapSpecialAttrFields() : void
      {
         if(!this._swapSpecialMode)
         {
            return;
         }
         if(this._swapAttrFieldA)
         {
            this._swapAttrFieldA.htmlText = this.buildSwapSpecialAttrHtml(this._swapDataA as EqpData);
         }
         if(this._swapAttrFieldB)
         {
            this._swapAttrFieldB.htmlText = this.buildSwapSpecialAttrHtml(this._swapDataB as EqpData);
         }
      }
      
      public function showVipSweepWindow() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:MRadioButtonF = null;
         var _loc5_:MButton3 = null;
         if(this._vipSweepWindow != null && contains(this._vipSweepWindow))
         {
            removeChild(this._vipSweepWindow);
            this._vipSweepWindow = null;
            return;
         }
         this._vipSweepRewardData = null;
         this._vipSweepTabButtons = [];
         this._vipSweepTabIds = [];
         this._vipSweepWindow = new UIWindow(690,470,true);
         this._vipSweepWindow.title = "高手速成";
         this._vipSweepWindow.x = (Config.STAGE_WIDTH - this._vipSweepWindow.width) / 2;
         this._vipSweepWindow.y = (Config.STAGE_HEIGHT - this._vipSweepWindow.height) / 2;
         this._vipSweepWindow.addEventListener(MouseEvent.MOUSE_WHEEL,this.onVipSweepMouseWheel,false,0,true);
         this._vipSweepTipLabel = new MGlowLabel();
         this._vipSweepTipLabel.color = UIConfig.UI_GREEN;
         this._vipSweepTipLabel.text = "选择精英副本标题后可扫荡整关所有章节；或点击下方百炼忍传扫荡。(VIP10可用)";
         this._vipSweepTipLabel.setSize(650,20);
         this._vipSweepTipLabel.align = "center";
         this._vipSweepTipLabel.setPosition(20,42);
         this._vipSweepWindow.addChild(this._vipSweepTipLabel);
         _loc1_ = this.getVipSweepEliteCopyData();
         _loc2_ = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc3_ = _loc1_[_loc2_];
            _loc4_ = new MRadioButtonF();
            _loc4_.text = _loc3_.tabName;
            _loc4_.name = _loc2_;
            _loc4_.x = 20 + _loc2_ * 125;
            _loc4_.y = 78;
            _loc4_.addEventListener(MouseEvent.CLICK,this.onVipSweepTabClick,false,0,true);
            this._vipSweepWindow.addChild(_loc4_);
            this._vipSweepTabButtons.push(_loc4_);
            this._vipSweepTabIds.push(int(_loc3_.tabId));
            _loc2_++;
         }
         if(this._vipSweepTabButtons.length > 0)
         {
            this._vipSweepCurrentTabBtn = this._vipSweepTabButtons[0];
            this._vipSweepCurrentTabBtn.selected = true;
         }
         this._vipSweepStartBtn = BaseUtil.getButton("开始扫荡");
         this._vipSweepStartBtn.isScale9Grid = false;
         this._vipSweepStartBtn.width = 120;
         this._vipSweepStartBtn.x = 540;
         this._vipSweepStartBtn.y = 72;
         this._vipSweepStartBtn.addEventListener(MouseEvent.CLICK,this.onVipSweepHeroClick);
         this._vipSweepWindow.addChild(this._vipSweepStartBtn);
         this._vipSweepPveBtn = BaseUtil.getButton("百炼忍传扫荡");
         this._vipSweepPveBtn.isScale9Grid = false;
         this._vipSweepPveBtn.width = 120;
         this._vipSweepPveBtn.height = 26;
         this._vipSweepPveBtn.x = 540;
         this._vipSweepPveBtn.y = 104;
         this._vipSweepPveBtn.enabled = true;
         this._vipSweepPveBtn.addEventListener(MouseEvent.CLICK,this.onVipSweepPveClick);
         this._vipSweepWindow.addChild(this._vipSweepPveBtn);
         this._vipSweepTitleLabel = new MGlowLabel();
         this._vipSweepTitleLabel.color = UIConfig.UI_ORANGE;
         this._vipSweepTitleLabel.text = "请选择上方需要扫荡的精英副本！然后开始扫荡！";
         this._vipSweepTitleLabel.setSize(650,20);
         this._vipSweepTitleLabel.align = "left";
         this._vipSweepTitleLabel.setPosition(22,120);
         this._vipSweepWindow.addChild(this._vipSweepTitleLabel);
         this._vipSweepProgressBg = new Shape();
         this._vipSweepProgressBg.graphics.lineStyle(1,UIConfig.UI_ORANGE,0.9);
         this._vipSweepProgressBg.graphics.beginFill(329223,1);
         this._vipSweepProgressBg.graphics.drawRoundRect(0,0,646,18,8,8);
         this._vipSweepProgressBg.graphics.endFill();
         this._vipSweepProgressBg.x = 22;
         this._vipSweepProgressBg.y = 140;
         this._vipSweepWindow.addChild(this._vipSweepProgressBg);
         this._vipSweepProgressFill = new Shape();
         this._vipSweepProgressFill.x = this._vipSweepProgressBg.x;
         this._vipSweepProgressFill.y = this._vipSweepProgressBg.y;
         this._vipSweepWindow.addChild(this._vipSweepProgressFill);
         this._vipSweepProgressLine = new LineHPicF();
         this._vipSweepProgressLine.width = 636;
         this._vipSweepProgressLine.x = 22;
         this._vipSweepProgressLine.y = 162;
         this._vipSweepWindow.addChild(this._vipSweepProgressLine);
         this._vipSweepResultContainer = new Sprite();
         this._vipSweepResultPane = new ScrollPane();
         this._vipSweepResultPane.x = 34;
         this._vipSweepResultPane.y = 170;
         this._vipSweepResultPane.width = 630;
         this._vipSweepResultPane.height = 248;
         this._vipSweepResultPane.source = this._vipSweepResultContainer;
         this._vipSweepResultPane.verticalScrollPolicy = ScrollPolicy.ON;
         this._vipSweepResultPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this._vipSweepWindow.addChild(this._vipSweepResultPane);
         _loc5_ = BaseUtil.getButton("关闭");
         _loc5_.isScale9Grid = false;
         _loc5_.width = 90;
         _loc5_.x = (this._vipSweepWindow.width - _loc5_.width) / 2;
         _loc5_.y = 444;
         _loc5_.addEventListener(MouseEvent.CLICK,this.onVipSweepCloseClick,false,0,true);
         this._vipSweepWindow.addChild(_loc5_);
         addChild(this._vipSweepWindow);
         API.client.requestVip_sweepLoadPending();
      }
      
      public function showJobTransferWindow() : void
      {
         if(this._jobTransferWindow != null && contains(this._jobTransferWindow))
         {
            this.closeJobTransferWindow(null);
            return;
         }
         this._jobTransferPendingJob = 0;
         this._jobTransferCards = [];
         this._jobTransferWindow = new UIWindow(456,278,true);
         this._jobTransferWindow.title = "转职";
         this._jobTransferWindow.x = (Config.STAGE_WIDTH - 456) / 2;
         this._jobTransferWindow.y = (Config.STAGE_HEIGHT - 278) / 2;
         this._jobTransferWindow.closeBtn.addEventListener(MouseEvent.CLICK,this.onJobTransferWindowClose,false,0,true);
         var tip:MGlowLabel = new MGlowLabel();
         tip.color = UIConfig.UI_YELLOW;
         tip.text = "请选择目标职业，当前职业不可转职。";
         tip.setSize(404,20);
         tip.align = "center";
         tip.setPosition(26,42);
         this._jobTransferWindow.addChild(tip);
         this.createJobTransferCard(100,"火",14565412,18,74);
         this.createJobTransferCard(200,"水",4432639,122,74);
         this.createJobTransferCard(300,"雷",16766720,226,74);
         this.createJobTransferCard(400,"风",65399,330,74);
         this._jobTransferDesc = new TextField();
         this._jobTransferDesc.width = 404;
         this._jobTransferDesc.height = 74;
         this._jobTransferDesc.x = 22;
         this._jobTransferDesc.y = 184;
         this._jobTransferDesc.multiline = true;
         this._jobTransferDesc.wordWrap = true;
         this._jobTransferDesc.mouseEnabled = false;
         this._jobTransferDesc.defaultTextFormat = new TextFormat(null,12,16777215);
         this._jobTransferDesc.filters = BaseUtil.getGlowFilter();
         this._jobTransferWindow.addChild(this._jobTransferDesc);
         var closeBtn:MButton3 = BaseUtil.getButton("关闭");
         closeBtn.isScale9Grid = false;
         closeBtn.width = UIConfig.btn_width_six;
         closeBtn.x = (456 - closeBtn.width) / 2;
         closeBtn.y = 278 - closeBtn.height - UIConfig.BORDER_GAP;
         this._jobTransferCostLabel = new MGlowLabel();
         this._jobTransferCostLabel.color = 65280;
         this._jobTransferCostLabel.adjustContent = false;
         this._jobTransferCostLabel.align = "right";
         this._jobTransferCostLabel.setSize(180,20);
         this._jobTransferCostLabel.setPosition(closeBtn.x - 186,closeBtn.y + 4);
         this._jobTransferCostLabel.text = "转职消耗：转职凭证 x1";
         this._jobTransferWindow.addChild(this._jobTransferCostLabel);
         closeBtn.addEventListener(MouseEvent.CLICK,this.onJobTransferWindowClose,false,0,true);
         this._jobTransferWindow.addChild(closeBtn);
         this.updateJobTransferDesc(API.dataCenter.stats.job);
         addChild(this._jobTransferWindow);
      }
      
      private function onVipSweepHeroClick(param1:MouseEvent) : void
      {
         if(this._vipSweepCurrentTabBtn == null)
         {
            API.ui.addNotice("请先选择一个精英副本标题");
            return;
         }
         API.client.requestVip_sweep(int(this._vipSweepTabIds[int(this._vipSweepCurrentTabBtn.name)]));
         this._vipSweepTitleLabel.text = "正在扫荡中...";
         this._vipSweepQueue = [];
         this._vipSweepProgressIndex = 0;
         this.updateVipSweepProgress(0,1);
         this.clearVipSweepResultRows();
      }
      
      private function onVipSweepPveClick(param1:MouseEvent) : void
      {
         if(this._vipSweepProgressTimer)
         {
            this._vipSweepProgressTimer.stop();
         }
         API.client.requestVip_pveSweep();
         this._vipSweepTitleLabel.text = "正在扫荡百炼忍传...";
         this._vipSweepQueue = [];
         this._vipSweepProgressIndex = 0;
         this.updateVipSweepProgress(0,1);
      }
      
      public function onVip_pveSweepResult(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(this._vipSweepWindow == null || !contains(this._vipSweepWindow))
         {
            this.showVipSweepWindow();
         }
         if(Boolean(param1) && Boolean(param1.preserveEliteResults))
         {
            this._vipSweepTitleLabel.text = "请先领取精英副本扫荡奖励";
            this.updateVipSweepProgress(1,1);
            API.ui.addNotice("请先领取精英副本扫荡奖励");
            return;
         }
         if(this._vipSweepProgressTimer)
         {
            this._vipSweepProgressTimer.stop();
            this._vipSweepProgressTimer.removeEventListener(TimerEvent.TIMER,this.onVipSweepProgressTimer);
         }
         this.clearVipSweepResultRows();
         _loc2_ = param1 != null ? param1.results as Array : null;
         if(_loc2_ == null || _loc2_.length == 0)
         {
            this._vipSweepTitleLabel.text = "百炼忍传：本周已扫荡到历史最高关卡，无需重复扫荡";
            this.updateVipSweepProgress(1,1);
            API.ui.addNotice("百炼忍传暂无可扫荡的关卡");
            return;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            this.addVipPveSweepResultRow(_loc4_);
            _loc3_++;
         }
         this.updateVipSweepProgress(1,1);
         this._vipSweepTitleLabel.text = "百炼忍传扫荡完成：通关" + int(param1.sweptCount) + "关，获得阅历+" + int(param1.totalYueLi);
         this._vipSweepResultPane.verticalScrollPosition = 0;
         this._vipSweepResultPane.update();
         API.ui.addNotice("百炼忍传扫荡完成");
      }
      
      private function addVipPveSweepResultRow(param1:Object) : void
      {
         var _loc2_:Sprite = new Sprite();
         var _loc3_:MGlowLabel = new MGlowLabel();
         var _loc4_:MGlowLabel = new MGlowLabel();
         var _loc5_:Sprite = null;
         _loc2_.x = 0;
         _loc2_.y = this._vipSweepResultContainer.height;
         _loc3_.color = UIConfig.UI_ORANGE;
         _loc3_.text = "[第" + int(param1.level) + "关] " + param1.name;
         _loc3_.setSize(360,20);
         _loc3_.align = "left";
         _loc3_.setPosition(4,8);
         _loc2_.addChild(_loc3_);
         _loc4_.color = 65280;
         _loc4_.text = "阅历 +" + int(param1.yueLi);
         _loc4_.setSize(200,20);
         _loc4_.align = "left";
         _loc4_.setPosition(380,8);
         _loc2_.addChild(_loc4_);
         _loc5_ = new LineHPicF();
         _loc5_.width = 610;
         _loc5_.x = 0;
         _loc5_.y = 30;
         _loc2_.addChild(_loc5_);
         this._vipSweepResultContainer.addChild(_loc2_);
      }
      
      private function onVipSweepTabClick(param1:MouseEvent) : void
      {
         if(this._vipSweepCurrentTabBtn)
         {
            this._vipSweepCurrentTabBtn.selected = false;
         }
         this._vipSweepCurrentTabBtn = param1.currentTarget as MRadioBtn;
         this._vipSweepCurrentTabBtn.selected = true;
      }
      
      private function getVipSweepEliteCopyData() : Array
      {
         var _loc1_:Array = [];
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"Hero");
         var _loc3_:String = null;
         var _loc4_:Object = null;
         for(_loc3_ in _loc2_)
         {
            _loc4_ = _loc2_[_loc3_];
            _loc4_.tabId = int(_loc3_);
            _loc1_.push(_loc4_);
         }
         return _loc1_;
      }
      
      public function onVip_sweepResult(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         if(this._vipSweepWindow == null || !contains(this._vipSweepWindow))
         {
            this.showVipSweepWindow();
         }
         this._vipSweepRewardData = param1;
         _loc2_ = param1.results as Array;
         if(Boolean(param1) && Boolean(param1.restored))
         {
            if(this._vipSweepProgressTimer)
            {
               this._vipSweepProgressTimer.stop();
               this._vipSweepProgressTimer.removeEventListener(TimerEvent.TIMER,this.onVipSweepProgressTimer);
               this._vipSweepProgressTimer = null;
            }
            this.clearVipSweepResultRows();
            _loc2_ = _loc2_ != null ? _loc2_ : [];
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               this.addVipSweepResultRow(_loc2_[_loc3_],_loc3_);
               _loc3_++;
            }
            this._vipSweepQueue = [];
            this._vipSweepProgressIndex = _loc2_.length;
            this.updateVipSweepProgress(1,1);
            this._vipSweepTitleLabel.text = _loc2_.length > 0 ? "待领取扫荡奖励" : "暂无待领取扫荡奖励";
            this._vipSweepResultPane.verticalScrollPosition = 0;
            this._vipSweepResultPane.update();
            return;
         }
         this._vipSweepTitleLabel.text = "正在扫荡中...";
         this.clearVipSweepResultRows();
         this._vipSweepQueue = _loc2_ != null ? _loc2_.concat() : [];
         this._vipSweepProgressIndex = 0;
         if(this._vipSweepProgressTimer)
         {
            this._vipSweepProgressTimer.stop();
            this._vipSweepProgressTimer.removeEventListener(TimerEvent.TIMER,this.onVipSweepProgressTimer);
         }
         if(this._vipSweepQueue.length > 0)
         {
            this._vipSweepProgressTimer = new Timer(260,this._vipSweepQueue.length);
            this._vipSweepProgressTimer.addEventListener(TimerEvent.TIMER,this.onVipSweepProgressTimer,false,0,true);
            this._vipSweepProgressTimer.start();
         }
         else
         {
            this._vipSweepTitleLabel.text = "本次扫荡结束";
            this.updateVipSweepProgress(1,1);
            API.ui.addNotice("本次扫荡结束");
         }
      }
      
      public function onVip_sweepClaimResult(param1:Object) : void
      {
         if(Boolean(param1) && Boolean(param1.success))
         {
            this.disableVipSweepResultButton(int(param1.rewardId));
         }
         else
         {
            this.enableVipSweepResultButton(int(param1.rewardId));
         }
      }
      
      private function clearVipSweepResultRows() : void
      {
         while(this._vipSweepResultContainer.numChildren > 0)
         {
            this._vipSweepResultContainer.removeChildAt(0);
         }
      }
      
      private function addVipSweepResultRow(param1:Object, param2:int) : void
      {
         var _loc3_:Sprite = new Sprite();
         var _loc4_:MGlowLabel = new MGlowLabel();
         var _loc4b_:MGlowLabel = new MGlowLabel();
         var _loc5_:Array = this.buildVipSweepDisplayItems(param1.items as Array);
         var _loc6_:int = 0;
         var _loc7_:SimpleItemCell = null;
         var _loc8_:MButton3 = null;
         var _loc9_:Object = null;
         var _loc10_:MGlowLabel = null;
         var _loc11_:Sprite = null;
         var _loc12_:MGlowLabel = null;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         _loc3_.x = 0;
         _loc3_.y = this._vipSweepResultContainer.height;
         _loc4_.color = UIConfig.UI_ORANGE;
         _loc4_.text = "[扫荡完成] : " + param1.chapterName;
         _loc4_.setSize(255,20);
         _loc4_.align = "left";
         _loc4_.setPosition(4,10);
         _loc3_.addChild(_loc4_);
         _loc4b_.color = 10066329;
         _loc4b_.text = "扫荡完成";
         _loc4b_.setSize(100,18);
         _loc4b_.align = "left";
         _loc4b_.setPosition(4,34);
         _loc3_.addChild(_loc4b_);
         if(_loc5_ != null && _loc5_.length > 0)
         {
            _loc13_ = Math.min(_loc5_.length,15);
            _loc14_ = Math.max(1,Math.ceil(_loc13_ / 5));
            _loc6_ = 0;
            while(_loc6_ < _loc13_)
            {
               _loc9_ = _loc5_[_loc6_];
               _loc7_ = new SimpleItemCell(true);
               _loc7_.x = 262 + _loc6_ % 5 * 42;
               _loc7_.y = int(_loc6_ / 5) * 42;
               if(Boolean(_loc9_.previewData))
               {
                  _loc7_.itemData = ItemFactory.IItem2ItemData(this.buildVipSweepPreviewItem(_loc9_));
               }
               else
               {
                  _loc7_.itemData = ItemFactory.createSingleItem(int(_loc9_.itemId));
               }
               if(this.isVipSweepEquipDisplayItem(_loc9_))
               {
                  _loc7_.countLabel.text = "";
               }
               else
               {
                  _loc7_.countLabel.text = "x" + int(_loc9_.count);
               }
               _loc3_.addChild(_loc7_);
               _loc6_++;
            }
         }
         else
         {
            _loc12_ = new MGlowLabel();
            _loc12_.color = 14681092;
            _loc12_.text = "已通关！本次扫荡无奖励！";
            _loc12_.setSize(220,20);
            _loc12_.align = "left";
            _loc12_.setPosition(262,22);
            _loc3_.addChild(_loc12_);
         }
         _loc10_ = new MGlowLabel();
         _loc10_.color = 65280;
         _loc10_.text = "金币：" + int(param1.goldReward);
         _loc10_.setSize(120,18);
         _loc10_.align = "left";
         _loc10_.setPosition(474,52);
         _loc3_.addChild(_loc10_);
         _loc8_ = BaseUtil.getButton("领取");
         _loc8_.isScale9Grid = false;
         _loc8_.width = 70;
         _loc8_.height = 26;
         _loc8_.x = 542;
         _loc8_.y = 29;
         _loc8_.name = param1.rewardId;
         _loc8_.data = int(param1.copyId);
         _loc8_.addEventListener(MouseEvent.CLICK,this.onVipSweepClaimClick,false,0,true);
         if(param1.hasOwnProperty("canClaim") && !param1.canClaim)
         {
            _loc8_.enabled = false;
            _loc8_.text = "已通关";
         }
         _loc3_.addChild(_loc8_);
         _loc11_ = new LineHPicF();
         _loc11_.width = 610;
         _loc11_.x = 0;
         _loc11_.y = 39 + _loc14_ * 42;
         _loc3_.addChild(_loc11_);
         this._vipSweepResultContainer.addChild(_loc3_);
         this._vipSweepResultPane.verticalScrollPosition = this._vipSweepResultContainer.height;
      }
      
      private function buildVipSweepDisplayItems(param1:Array) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         if(param1 == null)
         {
            return _loc2_;
         }
         for each(_loc3_ in param1)
         {
            if(this.isVipSweepEquipDisplayItem(_loc3_))
            {
               _loc4_ = Math.max(1,int(_loc3_.count));
               while(_loc4_ > 0)
               {
                  _loc5_ = {};
                  this.copyVipSweepDisplayItem(_loc3_,_loc5_);
                  _loc5_.count = 1;
                  _loc2_.push(_loc5_);
                  _loc4_--;
               }
            }
            else
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      private function isVipSweepEquipDisplayItem(param1:Object) : Boolean
      {
         return Boolean(param1) && int(param1.previewType) == 1;
      }
      
      private function copyVipSweepDisplayItem(param1:Object, param2:Object) : void
      {
         var _loc3_:String = null;
         for(_loc3_ in param1)
         {
            param2[_loc3_] = param1[_loc3_];
         }
      }
      
      private function onVipSweepClaimClick(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         if(_loc2_)
         {
            _loc2_.enabled = false;
            API.client.requestVip_sweepClaim(int(_loc2_.name),int(_loc2_.data));
         }
      }
      
      private function buildVipSweepPreviewItem(param1:Object) : *
      {
         var _loc2_:Object = param1.previewData;
         var _loc3_:CocoItem = null;
         var _loc4_:CocoEquip = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         var _loc7_:EquipPlusInfo = null;
         var _loc8_:EquipInlayInfo = null;
         if(_loc2_ == null)
         {
            return null;
         }
         if(int(param1.previewType) == 1)
         {
            _loc4_ = new CocoEquip();
            _loc4_.itemId = int(_loc2_.itemId);
            _loc4_.position = int(_loc2_.position);
            _loc4_.quantity = int(_loc2_.quantity);
            _loc4_.price = int(_loc2_.price);
            _loc4_.moneyType = int(_loc2_.moneyType);
            _loc4_.canTrade = int(_loc2_.canTrade);
            _loc4_.owner = _loc2_.owner;
            _loc4_.expiration = Number(_loc2_.expiration);
            _loc4_.uniqueId = Number(_loc2_.uniqueId);
            _loc4_.aptitude = int(_loc2_.aptitude);
            _loc4_.maxEndure = int(_loc2_.maxEndure);
            _loc4_.endure = int(_loc2_.endure);
            _loc4_.baseAttrType = int(_loc2_.baseAttrType);
            _loc4_.baseAttrValue = int(_loc2_.baseAttrValue);
            _loc4_.bornAttrValue = int(_loc2_.bornAttrValue);
            _loc4_.strengthValue = int(_loc2_.strengthValue);
            _loc4_.strengthLevel = int(_loc2_.strengthLevel);
            _loc4_.forgeAdditiveRatio = int(_loc2_.forgeAdditiveRatio);
            _loc4_.taleAttrType = int(_loc2_.taleAttrType);
            _loc4_.taleAttrValue = int(_loc2_.taleAttrValue);
            _loc4_.specialLevel = int(_loc2_.specialLevel);
            _loc4_.specialEffectType = int(_loc2_.specialEffectType);
            _loc4_.afterimageFlag = int(_loc2_.afterimageFlag);
            _loc4_.crashTime = int(_loc2_.crashTime);
            _loc4_.carve_id = int(_loc2_.carveId);
            _loc4_.carve_type = int(_loc2_.carveType);
            _loc4_.carve_value = int(_loc2_.carveValue);
            _loc4_.stageup120Persent = int(_loc2_.stageUp120Percent);
            _loc4_.reforgeTime = Number(_loc2_.reforgeTime);
            _loc4_.plusAttrList = [];
            _loc5_ = _loc2_.plusAttrs as Array;
            if(_loc5_ != null)
            {
               for each(_loc6_ in _loc5_)
               {
                  _loc7_ = new EquipPlusInfo();
                  _loc7_.subAttrType = int(_loc6_.type);
                  _loc7_.subArrtValue = int(_loc6_.value);
                  _loc4_.plusAttrList.push(_loc7_);
               }
            }
            _loc4_.specialAttrList = [];
            _loc5_ = _loc2_.specialAttrs as Array;
            if(_loc5_ != null)
            {
               for each(_loc6_ in _loc5_)
               {
                  _loc7_ = new EquipPlusInfo();
                  _loc7_.subAttrType = int(_loc6_.type);
                  _loc7_.subArrtValue = int(_loc6_.value);
                  _loc4_.specialAttrList.push(_loc7_);
               }
            }
            _loc4_.mythAttrList = [];
            _loc5_ = _loc2_.mythAttrs as Array;
            if(_loc5_ != null)
            {
               for each(_loc6_ in _loc5_)
               {
                  _loc7_ = new EquipPlusInfo();
                  _loc7_.subAttrType = int(_loc6_.type);
                  _loc7_.subArrtValue = int(_loc6_.value);
                  _loc4_.mythAttrList.push(_loc7_);
               }
            }
            _loc4_.strengthInfo = _loc2_.strengthInfo as Array || [];
            _loc4_.inlayList = [];
            _loc5_ = _loc2_.inlayStones as Array;
            if(_loc5_ != null)
            {
               for each(_loc6_ in _loc5_)
               {
                  _loc8_ = new EquipInlayInfo();
                  _loc8_.stoneId = int(_loc6_.stoneId);
                  _loc8_.stoneLevel = int(_loc6_.stoneLevel);
                  _loc8_.attrType = int(_loc6_.attrType);
                  _loc8_.skillId = int(_loc6_.skillId);
                  _loc8_.attrValue = int(_loc6_.attrValue);
                  _loc4_.inlayList.push(_loc8_);
               }
            }
            return _loc4_;
         }
         _loc3_ = new CocoItem();
         _loc3_.itemId = int(_loc2_.itemId);
         _loc3_.position = int(_loc2_.position);
         _loc3_.quantity = int(_loc2_.quantity);
         _loc3_.price = int(_loc2_.price);
         _loc3_.moneyType = int(_loc2_.moneyType);
         _loc3_.canTrade = int(_loc2_.canTrade);
         _loc3_.owner = _loc2_.owner;
         _loc3_.expiration = Number(_loc2_.expiration);
         _loc3_.uniqueId = Number(_loc2_.uniqueId);
         return _loc3_;
      }
      
      private function disableVipSweepResultButton(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Sprite = null;
         var _loc4_:int = 0;
         var _loc5_:MButton3 = null;
         _loc2_ = 0;
         while(_loc2_ < this._vipSweepResultContainer.numChildren)
         {
            _loc3_ = this._vipSweepResultContainer.getChildAt(_loc2_) as Sprite;
            if(_loc3_ != null && _loc3_.numChildren > 0)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc3_.numChildren)
               {
                  _loc5_ = _loc3_.getChildAt(_loc4_) as MButton3;
                  if(_loc5_ != null && int(_loc5_.name) == param1)
                  {
                     _loc5_.enabled = false;
                     _loc5_.text = "已领取";
                     return;
                  }
                  _loc4_++;
               }
            }
            _loc2_++;
         }
      }
      
      private function enableVipSweepResultButton(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Sprite = null;
         var _loc4_:int = 0;
         var _loc5_:MButton3 = null;
         _loc2_ = 0;
         while(_loc2_ < this._vipSweepResultContainer.numChildren)
         {
            _loc3_ = this._vipSweepResultContainer.getChildAt(_loc2_) as Sprite;
            if(_loc3_ != null && _loc3_.numChildren > 0)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc3_.numChildren)
               {
                  _loc5_ = _loc3_.getChildAt(_loc4_) as MButton3;
                  if(_loc5_ != null && int(_loc5_.name) == param1)
                  {
                     _loc5_.enabled = true;
                     _loc5_.text = "领取";
                     return;
                  }
                  _loc4_++;
               }
            }
            _loc2_++;
         }
      }
      
      private function onVipSweepCloseClick(param1:MouseEvent) : void
      {
         if(this._vipSweepProgressTimer)
         {
            this._vipSweepProgressTimer.stop();
            this._vipSweepProgressTimer.removeEventListener(TimerEvent.TIMER,this.onVipSweepProgressTimer);
            this._vipSweepProgressTimer = null;
         }
         if(this._vipSweepWindow)
         {
            this._vipSweepWindow.removeEventListener(MouseEvent.MOUSE_WHEEL,this.onVipSweepMouseWheel);
         }
         if(this._vipSweepWindow && contains(this._vipSweepWindow))
         {
            removeChild(this._vipSweepWindow);
            this._vipSweepWindow = null;
         }
      }
      
      private function onVipSweepMouseWheel(param1:MouseEvent) : void
      {
         if(this._vipSweepResultPane == null)
         {
            return;
         }
         this._vipSweepResultPane.verticalScrollPosition -= param1.delta * 4;
         if(this._vipSweepResultPane.verticalScrollPosition < 0)
         {
            this._vipSweepResultPane.verticalScrollPosition = 0;
         }
         else if(this._vipSweepResultPane.verticalScrollPosition > this._vipSweepResultPane.maxVerticalScrollPosition)
         {
            this._vipSweepResultPane.verticalScrollPosition = this._vipSweepResultPane.maxVerticalScrollPosition;
         }
         this._vipSweepResultPane.update();
      }
      
      private function onVipSweepProgressTimer(param1:TimerEvent) : void
      {
         if(this._vipSweepQueue == null || this._vipSweepProgressIndex >= this._vipSweepQueue.length)
         {
            return;
         }
         this.addVipSweepResultRow(this._vipSweepQueue[this._vipSweepProgressIndex],this._vipSweepProgressIndex);
         ++this._vipSweepProgressIndex;
         this.updateVipSweepProgress(this._vipSweepProgressIndex,this._vipSweepQueue.length);
         this._vipSweepTitleLabel.text = "正在扫荡中... " + this._vipSweepProgressIndex + "/" + this._vipSweepQueue.length;
         this._vipSweepResultPane.update();
         if(this._vipSweepProgressIndex >= this._vipSweepQueue.length)
         {
            this._vipSweepProgressTimer.stop();
            this._vipSweepTitleLabel.text = "本次扫荡结束";
            this._vipSweepResultPane.verticalScrollPosition = 0;
            this._vipSweepResultPane.update();
            API.ui.addNotice("本次扫荡结束");
         }
      }
      
      private function updateVipSweepProgress(param1:int, param2:int) : void
      {
         var _loc3_:Number = Number(NaN);
         var _loc4_:Number = Number(NaN);
         if(this._vipSweepProgressFill == null)
         {
            return;
         }
         _loc3_ = param2 <= 0 ? 0 : Math.min(1,param1 / param2);
         _loc4_ = 646 * _loc3_;
         this._vipSweepProgressFill.graphics.clear();
         this._vipSweepProgressFill.graphics.beginFill(1326430,1);
         this._vipSweepProgressFill.graphics.drawRoundRect(0,0,_loc4_,18,8,8);
         this._vipSweepProgressFill.graphics.endFill();
         this._vipSweepProgressFill.graphics.beginFill(57343,0.18);
         this._vipSweepProgressFill.graphics.drawRoundRect(1,1,Math.max(0,_loc4_ - 2),7,6,6);
         this._vipSweepProgressFill.graphics.endFill();
         this._vipSweepProgressFill.graphics.beginFill(3368703,1);
         this._vipSweepProgressFill.graphics.drawRoundRect(1,8,Math.max(0,_loc4_ - 2),9,6,6);
         this._vipSweepProgressFill.graphics.endFill();
      }
      
      private function createJobTransferCard(param1:int, param2:String, param3:uint, param4:Number, param5:Number) : void
      {
         var _loc6_:Sprite = new Sprite();
         var _loc7_:Shape = new Shape();
         var _loc8_:Shape = new Shape();
         var _loc9_:TextField = new TextField();
         var _loc10_:TextField = new TextField();
         _loc6_.name = param1;
         _loc6_.x = param4;
         _loc6_.y = param5;
         _loc6_.buttonMode = true;
         _loc6_.useHandCursor = true;
         _loc6_.mouseChildren = false;
         _loc6_.addChild(_loc7_);
         _loc8_.graphics.beginFill(param3,1);
         _loc8_.graphics.drawCircle(48,32,22);
         _loc8_.graphics.endFill();
         _loc6_.addChild(_loc8_);
         _loc9_.width = 96;
         _loc9_.height = 40;
         _loc9_.x = 0;
         _loc9_.y = 14;
         _loc9_.mouseEnabled = false;
         _loc9_.selectable = false;
         _loc9_.defaultTextFormat = new TextFormat(null,28,16777215,true,null,null,null,null,"center");
         _loc9_.filters = BaseUtil.getGlowFilter();
         _loc9_.text = param2;
         _loc6_.addChild(_loc9_);
         _loc10_.width = 96;
         _loc10_.height = 22;
         _loc10_.x = 0;
         _loc10_.y = 72;
         _loc10_.mouseEnabled = false;
         _loc10_.selectable = false;
         _loc10_.defaultTextFormat = new TextFormat(null,12,16777215,true,null,null,null,null,"center");
         _loc10_.filters = BaseUtil.getGlowFilter();
         _loc10_.text = JobTool.getJobName(param1);
         _loc6_.addChild(_loc10_);
         _loc6_.addEventListener(MouseEvent.ROLL_OVER,this.onJobTransferOver,false,0,true);
         _loc6_.addEventListener(MouseEvent.CLICK,this.onJobTransferClick,false,0,true);
         this._jobTransferWindow.addChild(_loc6_);
         this._jobTransferCards.push(_loc6_);
         this.applyJobTransferCardState(_loc6_,_loc7_,param1,false);
      }
      
      private function onJobTransferOver(param1:MouseEvent) : void
      {
         this.updateJobTransferDesc(int(param1.currentTarget.name));
      }
      
      private function onJobTransferClick(param1:MouseEvent) : void
      {
         var _loc2_:int = int(param1.currentTarget.name);
         if(_loc2_ == API.dataCenter.stats.job)
         {
            return;
         }
         this._jobTransferPendingJob = _loc2_;
         MDialog.showMessageDialog("确定要转职为【" + JobTool.getJobName(_loc2_) + "】吗？",stage,this.onJobTransferConfirm,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function onJobTransferConfirm(param1:int) : void
      {
         if(param1 != MDialog.OK || this._jobTransferPendingJob <= 0)
         {
            return;
         }
         API.client.requestNPCMoreTalkEx(NPCTalkCmdType.MENU,this._jobTransferPendingJob);
         this.closeJobTransferWindow(null);
      }
      
      private function onJobTransferWindowClose(param1:MouseEvent) : void
      {
         API.client.requestNPCMoreTalkEx(NPCTalkCmdType.CLOSE,-1);
         this.closeJobTransferWindow(null);
      }
      
      private function closeJobTransferWindow(param1:MouseEvent) : void
      {
         if(this._jobTransferWindow != null && contains(this._jobTransferWindow))
         {
            removeChild(this._jobTransferWindow);
         }
         this._jobTransferWindow = null;
         this._jobTransferDesc = null;
         this._jobTransferCostLabel = null;
         this._jobTransferCards = [];
      }
      
      private function updateJobTransferDesc(param1:int) : void
      {
         var _loc2_:Sprite = null;
         var _loc3_:Shape = null;
         if(this._jobTransferDesc)
         {
            this._jobTransferDesc.htmlText = "<font color=\'#fff000\'>" + JobTool.getJobName(param1) + "</font><br/>" + StringTool.getJobDesc(param1);
         }
         for each(_loc2_ in this._jobTransferCards)
         {
            _loc3_ = _loc2_.getChildAt(0) as Shape;
            this.applyJobTransferCardState(_loc2_,_loc3_,int(_loc2_.name),int(_loc2_.name) == param1);
         }
      }
      
      private function applyJobTransferCardState(param1:Sprite, param2:Shape, param3:int, param4:Boolean) : void
      {
         param2.graphics.clear();
         param2.graphics.beginFill(param4 ? 6702080 : 3355443,0.95);
         param2.graphics.drawRoundRect(0,0,96,98,12,12);
         param2.graphics.endFill();
         if(param3 == API.dataCenter.stats.job)
         {
            param1.filters = Style.getDisableFilter();
            param1.alpha = 0.72;
            param1.buttonMode = false;
            param1.useHandCursor = false;
         }
         else
         {
            param1.filters = param4 ? BaseUtil.getLightFilter(UIConfig.UI_YELLOW) : null;
            param1.alpha = 1;
            param1.buttonMode = true;
            param1.useHandCursor = true;
         }
      }
      
      private function createSwapAnimationUi(param1:int) : void
      {
         this._swapMaskLayer = new Sprite();
         this._swapMaskLayer.graphics.beginFill(0,0.55);
         this._swapMaskLayer.graphics.drawRect(2,32,416,this._swapWindow.height - 34);
         this._swapMaskLayer.graphics.endFill();
         this._swapMaskLayer.visible = false;
         this._swapWindow.addChild(this._swapMaskLayer);
         this._swapEffectLayer = new Sprite();
         this._swapEffectLayer.mouseEnabled = false;
         this._swapEffectLayer.mouseChildren = false;
         this._swapWindow.addChild(this._swapEffectLayer);
         this._swapLoadingBar = new GeneralInternalLoading();
         this._swapLoadingBar.text = this._swapSpecialMode ? "特性交换中..." : "属性交换中...";
         this._swapLoadingBar.percent = 0;
         this._swapLoadingBar.x = 210;
         this._swapLoadingBar.y = param1 - 20;
         this._swapLoadingBar.visible = false;
         this._swapWindow.addChild(this._swapLoadingBar);
      }
      
      private function updateSwapCostCount() : void
      {
         var count:int = int(API.dataCenter.getItemCountWithId(16000555,0));
         var countColor:String = count > 0 ? "#00FF00" : "#FF0000";
         this._swapCountLabel.htmlText = "消耗<font color=\'#00FF00\'>【研究所凭证】</font>1个  当前拥有：<font color=\'" + countColor + "\'>" + count + "</font>个";
      }
      
      private function showSwapCardIcon(container:Sprite, itemId:int, isA:Boolean) : void
      {
         this.clearSwapCardIcon(container,isA);
         var itemObj:Object = PicTool.getItemObject(itemId);
         if(itemObj)
         {
            var faceId:int = ObjectAccessor.getFromObject(itemObj,["info","face"]);
            if(faceId > 0)
            {
               var charSprite:CharacterSprite = API.characterHandler.getCharAliveLookJustFace(faceId) as CharacterSprite;
               if(charSprite)
               {
                  charSprite.x = 65;
                  charSprite.y = 120;
                  container.addChild(charSprite);
                  API.customHander.addTick(charSprite);
                  if(isA)
                  {
                     this._swapCharA = charSprite;
                  }
                  else
                  {
                     this._swapCharB = charSprite;
                  }
               }
            }
         }
         var nameObj:Object = StringTool.getItemStringObject(itemId);
         var nameLabel:MGlowLabel = new MGlowLabel();
         nameLabel.color = UIConfig.UI_ORANGE;
         nameLabel.text = nameObj ? nameObj.name : "";
         nameLabel.setSize(130,20);
         nameLabel.align = "center";
         nameLabel.setPosition(0,135);
         container.addChild(nameLabel);
      }
      
      private function clearSwapCardIcon(container:Sprite, isA:Boolean) : void
      {
         if(isA && this._swapCharA)
         {
            API.customHander.removeTick(this._swapCharA);
            this._swapCharA = null;
         }
         else if(!isA && this._swapCharB)
         {
            API.customHander.removeTick(this._swapCharB);
            this._swapCharB = null;
         }
         while(container.numChildren > 0)
         {
            container.removeChildAt(0);
         }
      }
      
      private function clearSwapWindow() : void
      {
         if(this._swapAnimTimer && this._swapAnimTimer.running)
         {
            this._swapAnimTimer.reset();
         }
         this._swapAnimating = false;
         if(this._swapEffectLayer)
         {
            this._swapEffectLayer.graphics.clear();
         }
         if(this._swapMaskLayer)
         {
            this._swapMaskLayer.visible = false;
            this._swapMaskLayer.alpha = 1;
         }
         if(this._swapLoadingBar)
         {
            this._swapLoadingBar.visible = false;
            this._swapLoadingBar.alpha = 1;
            this._swapLoadingBar.percent = 0;
         }
         if(this._swapBtn)
         {
            this._swapBtn.visible = true;
         }
         if(this._swapCountLabel)
         {
            this._swapCountLabel.visible = true;
         }
         this.updateSwapSpecialAttrFields();
         this._swapDataA = null;
         this._swapDataB = null;
         if(this._swapCellA)
         {
            this._swapCellA.itemData = null;
            this._swapCellA.mouseEnabled = true;
         }
         if(this._swapCellB)
         {
            this._swapCellB.itemData = null;
            this._swapCellB.mouseEnabled = true;
         }
         if(this._swapIconA)
         {
            this.clearSwapCardIcon(this._swapIconA,true);
         }
         if(this._swapIconB)
         {
            this.clearSwapCardIcon(this._swapIconB,false);
         }
         this.updateSwapSpecialAttrFields();
      }
      
      private function onSwapCellADblClick(param1:MouseEvent) : void
      {
         if(this._swapDataA != null)
         {
            this._swapDataA = null;
            this._swapCellA.itemData = null;
            this._swapCellA.nameField.text = "放入";
            this.clearSwapCardIcon(this._swapIconA,true);
            this.updateSwapSpecialAttrFields();
         }
      }
      
      private function onSwapCellBDblClick(param1:MouseEvent) : void
      {
         if(this._swapDataB != null)
         {
            this._swapDataB = null;
            this._swapCellB.itemData = null;
            this._swapCellB.nameField.text = "放入";
            this.clearSwapCardIcon(this._swapIconB,false);
            this.updateSwapSpecialAttrFields();
         }
      }
      
      private function showSwapDialog(msg:String, callback:Function = null, showCancel:Boolean = false) : void
      {
         var dlg:MDialog = MDialog.showMessageDialog(msg,stage,callback,true,showCancel ? 3 : 1);
         if(dlg && dlg.parent && this.contains(dlg.parent))
         {
            this.setChildIndex(dlg.parent,this.numChildren - 1);
         }
      }
      
      private function onSwapDropA(param1:ItemData, param2:SimpleItemCell) : void
      {
         var dragMgr:DragManager = DragManager.getInstance();
         if(dragMgr.dragData && dragMgr.dragSource == DragManager.ITEM_WINDOW)
         {
            if(int(param1.id / 10000) != 121)
            {
               this.showSwapDialog("只能放入变身卡");
               return;
            }
            if(param1.position <= 0)
            {
               this.showSwapDialog("请先将变身卡卸下到背包再操作");
               return;
            }
            if(param1.expiration > 0)
            {
               this.showSwapDialog(this._swapSpecialMode ? "有期限的变身卡无法交换特性属性" : "有期限的变身卡无法交换属性");
               return;
            }
            var eqpA:EqpData = param1 as EqpData;
            if(!this._swapSpecialMode && eqpA != null && eqpA.reforgeTime > 0)
            {
               this.showSwapDialog("此变身卡已交换过属性，无法再次交换");
               return;
            }
            if(this._swapDataB != null && param1.position == this._swapDataB.position)
            {
               this.showSwapDialog("不能放入相同的变身卡");
               return;
            }
            this._swapDataA = param1;
            this._swapCellA.itemData = param1;
            this.showSwapCardIcon(this._swapIconA,param1.id,true);
            this.updateSwapSpecialAttrFields();
            dragMgr.removeDragDataProxy();
         }
      }
      
      private function onSwapDropB(param1:ItemData, param2:SimpleItemCell) : void
      {
         var dragMgr:DragManager = DragManager.getInstance();
         if(dragMgr.dragData && dragMgr.dragSource == DragManager.ITEM_WINDOW)
         {
            if(int(param1.id / 10000) != 121)
            {
               this.showSwapDialog("只能放入变身卡");
               return;
            }
            if(param1.position <= 0)
            {
               this.showSwapDialog("请先将变身卡卸下到背包再操作");
               return;
            }
            if(param1.expiration > 0)
            {
               this.showSwapDialog(this._swapSpecialMode ? "有期限的变身卡无法交换特性属性" : "有期限的变身卡无法交换属性");
               return;
            }
            var eqpB:EqpData = param1 as EqpData;
            if(!this._swapSpecialMode && eqpB != null && eqpB.reforgeTime > 0)
            {
               this.showSwapDialog("此变身卡已交换过属性，无法再次交换");
               return;
            }
            if(this._swapDataA != null && param1.position == this._swapDataA.position)
            {
               this.showSwapDialog("不能放入相同的变身卡");
               return;
            }
            this._swapDataB = param1;
            this._swapCellB.itemData = param1;
            this.showSwapCardIcon(this._swapIconB,param1.id,false);
            this.updateSwapSpecialAttrFields();
            dragMgr.removeDragDataProxy();
         }
      }
      
      private function onSwapBtnClick(param1:MouseEvent) : void
      {
         if(this._swapDataA == null || this._swapDataB == null)
         {
            this.showSwapDialog("请放入两张变身卡");
            return;
         }
         var count:int = int(API.dataCenter.getItemCountWithId(16000555,0));
         if(count < 1)
         {
            this.showSwapDialog("材料不足，需要1个研究所凭证");
            return;
         }
         this.showSwapDialog(this._swapSpecialMode ? "确定要交换这两张变身卡的特性属性吗？\n(消耗1个研究所凭证)" : "确定要交换这两张变身卡的属性吗？\n(消耗1个研究所凭证)",this.onSwapConfirm,true);
      }
      
      private function onSwapConfirm(param1:int) : void
      {
         if(param1 == 1 && this._swapDataA != null && this._swapDataB != null)
         {
            this.startSwapAnimation();
         }
      }
      
      private function startSwapAnimation() : void
      {
         if(this._swapAnimating)
         {
            return;
         }
         this._swapAnimating = true;
         if(this._swapBtn)
         {
            this._swapBtn.visible = false;
         }
         if(this._swapCountLabel)
         {
            this._swapCountLabel.visible = false;
         }
         if(this._swapCellA)
         {
            this._swapCellA.mouseEnabled = false;
         }
         if(this._swapCellB)
         {
            this._swapCellB.mouseEnabled = false;
         }
         this._swapMaskLayer.visible = true;
         this._swapLoadingBar.percent = 0;
         this._swapLoadingBar.alpha = 1;
         this._swapLoadingBar.visible = true;
         if(this._swapAnimTimer == null)
         {
            this._swapAnimTimer = new Timer(33,60);
            this._swapAnimTimer.addEventListener(TimerEvent.TIMER,this.onSwapAnimTick);
            this._swapAnimTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onSwapAnimComplete);
         }
         this._swapAnimTimer.reset();
         this._swapAnimTimer.start();
         this.onSwapAnimTick(null);
      }
      
      private function drawLightning(param1:Sprite, param2:Number, param3:Number, param4:Number, param5:Number, param6:int, param7:Number, param8:uint, param9:Number, param10:Number) : void
      {
         var _loc11_:int = 0;
         var _loc12_:Number = Number(NaN);
         var _loc13_:Number = Number(NaN);
         var _loc14_:Number = Number(NaN);
         param1.graphics.lineStyle(param10,param8,param9);
         param1.graphics.moveTo(param2,param3);
         _loc11_ = 1;
         while(_loc11_ < param6)
         {
            _loc12_ = _loc11_ / param6;
            _loc13_ = param2 + (param4 - param2) * _loc12_ + (Math.random() - 0.5) * param7 * 0.3;
            _loc14_ = param3 + (param5 - param3) * _loc12_ + (Math.random() - 0.5) * param7 * 2;
            param1.graphics.lineTo(_loc13_,_loc14_);
            _loc11_++;
         }
         param1.graphics.lineTo(param4,param5);
      }
      
      private function onSwapAnimTick(param1:TimerEvent) : void
      {
         var _loc7_:Number = Number(NaN);
         var _loc8_:Number = Number(NaN);
         var _loc9_:Number = Number(NaN);
         var _loc2_:Number = this._swapAnimTimer.currentCount / 60;
         if(_loc2_ > 1)
         {
            _loc2_ = 1;
         }
         var _loc3_:int = 150;
         var _loc4_:int = 230;
         var _loc5_:int = 320;
         var _loc6_:int = 230;
         this._swapEffectLayer.graphics.clear();
         if(this._swapLoadingBar)
         {
            this._swapLoadingBar.percent = _loc2_ * 100;
         }
         if(_loc2_ < 0.85)
         {
            this.drawLightning(this._swapEffectLayer,_loc3_,_loc4_,_loc5_,_loc6_,12,18,16777215,0.95,3);
            this.drawLightning(this._swapEffectLayer,_loc3_,_loc4_,_loc5_,_loc6_,14,24,16307455,0.85,2);
            this.drawLightning(this._swapEffectLayer,_loc3_,_loc4_,_loc5_,_loc6_,16,30,13395711,0.75,1.5);
            this.drawLightning(this._swapEffectLayer,_loc3_,_loc4_,_loc5_,_loc6_,18,36,10040319,0.6,1.5);
            this.drawLightning(this._swapEffectLayer,_loc3_,_loc4_,_loc5_,_loc6_,12,22,16777215,0.85,2);
            this._swapEffectLayer.graphics.lineStyle(2,13395711,0.5 + 0.4 * Math.sin(_loc2_ * Math.PI * 8));
            this._swapEffectLayer.graphics.drawCircle(_loc3_,_loc4_,52);
            this._swapEffectLayer.graphics.drawCircle(_loc5_,_loc6_,52);
            this._swapEffectLayer.graphics.lineStyle(1,10040319,0.4 + 0.3 * Math.sin(_loc2_ * Math.PI * 8 + Math.PI / 2));
            this._swapEffectLayer.graphics.drawCircle(_loc3_,_loc4_,60);
            this._swapEffectLayer.graphics.drawCircle(_loc5_,_loc6_,60);
            _loc7_ = 1 + 0.06 * Math.sin(_loc2_ * Math.PI * 8);
            if(this._swapCharA)
            {
               this._swapCharA.scaleX = this._swapCharA.scaleY = _loc7_;
            }
            if(this._swapCharB)
            {
               this._swapCharB.scaleX = this._swapCharB.scaleY = _loc7_;
            }
         }
         else
         {
            _loc8_ = (_loc2_ - 0.85) / 0.15;
            _loc9_ = 1 - _loc8_;
            this._swapEffectLayer.graphics.lineStyle(8,16777215,_loc9_ * 0.95);
            this._swapEffectLayer.graphics.drawCircle(_loc3_,_loc4_,55 + 70 * _loc8_);
            this._swapEffectLayer.graphics.drawCircle(_loc5_,_loc6_,55 + 70 * _loc8_);
            this._swapEffectLayer.graphics.lineStyle(12,13395711,_loc9_ * 0.7);
            this._swapEffectLayer.graphics.drawCircle(_loc3_,_loc4_,62 + 80 * _loc8_);
            this._swapEffectLayer.graphics.drawCircle(_loc5_,_loc6_,62 + 80 * _loc8_);
            this._swapEffectLayer.graphics.lineStyle(6,10040319,_loc9_ * 0.5);
            this._swapEffectLayer.graphics.drawCircle(_loc3_,_loc4_,72 + 95 * _loc8_);
            this._swapEffectLayer.graphics.drawCircle(_loc5_,_loc6_,72 + 95 * _loc8_);
            this._swapEffectLayer.graphics.beginFill(16777215,_loc9_ * 0.4);
            this._swapEffectLayer.graphics.drawCircle(_loc3_,_loc4_,(55 + 70 * _loc8_) * 0.7);
            this._swapEffectLayer.graphics.drawCircle(_loc5_,_loc6_,(55 + 70 * _loc8_) * 0.7);
            this._swapEffectLayer.graphics.endFill();
            this._swapEffectLayer.graphics.beginFill(13395711,_loc9_ * 0.3);
            this._swapEffectLayer.graphics.drawCircle(_loc3_,_loc4_,(55 + 70 * _loc8_) * 0.95);
            this._swapEffectLayer.graphics.drawCircle(_loc5_,_loc6_,(55 + 70 * _loc8_) * 0.95);
            this._swapEffectLayer.graphics.endFill();
            if(this._swapCharA)
            {
               this._swapCharA.scaleX = this._swapCharA.scaleY = 1 + 0.15 * _loc9_;
            }
            if(this._swapCharB)
            {
               this._swapCharB.scaleX = this._swapCharB.scaleY = 1 + 0.15 * _loc9_;
            }
            this._swapMaskLayer.alpha = 0.55 * _loc9_;
            if(this._swapLoadingBar)
            {
               this._swapLoadingBar.alpha = _loc9_;
            }
         }
      }
      
      private function onSwapAnimComplete(param1:TimerEvent) : void
      {
         this._swapAnimating = false;
         if(this._swapAnimTimer)
         {
            this._swapAnimTimer.reset();
         }
         this._swapMaskLayer.visible = false;
         this._swapMaskLayer.alpha = 1;
         if(this._swapLoadingBar)
         {
            this._swapLoadingBar.visible = false;
            this._swapLoadingBar.alpha = 1;
            this._swapLoadingBar.percent = 0;
         }
         if(this._swapEffectLayer)
         {
            this._swapEffectLayer.graphics.clear();
         }
         if(this._swapCharA)
         {
            this._swapCharA.scaleX = this._swapCharA.scaleY = 1;
         }
         if(this._swapCharB)
         {
            this._swapCharB.scaleX = this._swapCharB.scaleY = 1;
         }
         if(this._swapBtn)
         {
            this._swapBtn.visible = true;
         }
         if(this._swapCountLabel)
         {
            this._swapCountLabel.visible = true;
         }
         if(this._swapCellA)
         {
            this._swapCellA.mouseEnabled = true;
         }
         if(this._swapCellB)
         {
            this._swapCellB.mouseEnabled = true;
         }
         if(this._swapDataA != null && this._swapDataB != null)
         {
            if(this._swapSpecialMode)
            {
               API.client.requestTransformCardSpecialSwap(this._swapDataA.position,this._swapDataB.position);
            }
            else
            {
               API.client.requestTransformCardSwap(this._swapDataA.position,this._swapDataB.position);
            }
            this._swapDataA = null;
            this._swapDataB = null;
            this._swapCellA.itemData = null;
            this._swapCellB.itemData = null;
            this.clearSwapCardIcon(this._swapIconA,true);
            this.clearSwapCardIcon(this._swapIconB,false);
            this.updateSwapSpecialAttrFields();
            this.updateSwapCostCount();
         }
      }
      
      public function showFirstCZWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
         if(this.prizeWindow && Boolean(this.prizeWindow.parent))
         {
            this.prizeWindow.changeSCTab();
         }
      }
      
      public function showUpLevelGuideTipPane(param1:int) : void
      {
         var _loc2_:int = 0;
         if(GuideTipPane.hasLevelTip(param1))
         {
            this.__closeUpLevelGuideTipPane();
            this.upLevelGuideTipPane = new GuideTipPane();
            this.upLevelGuideTipPane.setUpLevelTipData(param1);
            this.upLevelGuideTipPane.addEventListener(GuideTipPaneEvent.CLOSE,this.__closeUpLevelGuideTipPane);
            this.upLevelGuideTipPane.setLocationCenter(true,false);
            this.upLevelGuideTipPane.y = Config.STAGE_HEIGHT - 180 - this.upLevelGuideTipPane.height;
            _loc2_ = getChildIndex(this.scrolledAnnouncePane);
            addChildAt(this.upLevelGuideTipPane,_loc2_);
         }
      }
      
      private function copyHandler(param1:MouseEvent) : void
      {
         System.setClipboard(this.questLog.text);
      }
      
      public function get otherCharWindow() : *
      {
         return this._windowMap[UIConfig.CHAR_OTHER_WINDOW_F];
      }
      
      public function get cashShopWindow() : *
      {
         return this._windowMap[UIConfig.CASH_SHOP_WINDOW2_F];
      }
      
      public function createWindow(param1:String) : MWindow
      {
         var _loc3_:MWindow = null;
         var _loc2_:String = param1;
         if(param1 == UIConfig.MY_STALL_WINDOW || param1 == UIConfig.OTHER_STALL_WINDOW)
         {
            param1 = UIConfig.STALL_WINDOW;
         }
         if(param1 == UIConfig.SELECT_PLAYER_1 || param1 == UIConfig.SELECT_PLAYER_2)
         {
            param1 = UIConfig.SELECT_PLAYER_WINDOW_F;
         }
         if(this._windowMap[_loc2_] == null)
         {
            if(param1 == UIConfig.WORLD_BOSS_WINDOW)
            {
               _loc3_ = new WorldBossWindow();
            }
            else if(param1 == UIConfig.TOWER_WINDOW)
            {
               _loc3_ = new TowerWindow();
            }
            else if(param1 == UIConfig.BOUNTY_WINDOW)
            {
               _loc3_ = new BountyWindow();
            }
            else if(param1 == UIConfig.BOUNTY_SEARCH_WINDOW)
            {
               _loc3_ = new BountySearchWindow();
            }
            else if(param1 == UIConfig.TOWER_RECORDS_WINDOW)
            {
               _loc3_ = new TowerRecordsWindow();
            }
            else if(param1 == UIConfig.RENJU_DUIHUAN_WINDOW)
            {
               _loc3_ = new RenJuDuiHuanWindow();
            }
            else if(param1 == UIConfig.RENJU_KAIGUANG_WINDOW)
            {
               _loc3_ = new RenJuKaiGuangWindow();
            }
            else if(param1 == UIConfig.AUCTION_BID_WINDOW)
            {
               _loc3_ = new AuctionBidWindow();
            }
            else if(param1 == UIConfig.XIULIAN_WINDOW)
            {
               _loc3_ = new XiuLianWindow();
            }
            else
            {
               _loc3_ = InstanceManager.createInstance(param1);
            }
            _loc3_.windowName = _loc2_;
            this._windowMap[_loc2_] = _loc3_;
            switch(param1)
            {
               case UIConfig.KEYBOARD_FRAME_F:
                  _loc3_.setLocationCenter(true,false);
                  _loc3_.y = 35;
                  break;
               case UIConfig.PRIZE_VIEW_BAR:
                  _loc3_.x = Config.STAGE_WIDTH - _loc3_.width >> 1;
                  _loc3_.y = Config.STAGE_HEIGHT - 140;
                  break;
               case UIConfig.TROOP_HP_PANE_F:
                  _loc3_.resize();
                  break;
               default:
                  _loc3_.setLocationCenter();
            }
         }
         return this._windowMap[_loc2_];
      }
      
      public function get remitKuafu3v3Window() : *
      {
         return this._windowMap[UIConfig.REMIT_3V3_WINDOW_F];
      }
      
      public function get wangBossWindow() : *
      {
         return this._windowMap[UIConfig.WANG_BOSS_WINDOW];
      }
      
      public function get worldBossWindow() : *
      {
         return this._windowMap[UIConfig.WORLD_BOSS_WINDOW];
      }
      
      public function get towerWindow() : *
      {
         return this._windowMap[UIConfig.TOWER_WINDOW];
      }
      
      public function get bountyWindow() : *
      {
         return this._windowMap[UIConfig.BOUNTY_WINDOW];
      }
      
      public function get towerRecordsWindow() : *
      {
         return this._windowMap[UIConfig.TOWER_RECORDS_WINDOW];
      }
      
      public function get towerChallengeHud() : TowerChallengeHud
      {
         return this._towerChallengeHud;
      }
      
      public function showActivityTaskWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.ACTIVITY_TASK_WINDOW);
      }
      
      public function get marryZengHuaWindow() : *
      {
         return this._windowMap[UIConfig.MARRY_ZENGHUA_WINDOW];
      }
      
      public function showShuangxiuWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.SHUANG_XIU_WINDOW_F,UIConfig.SELECT_PLAYER_WINDOW_IN_SHUANG_XIU_WINDOW_F);
      }
      
      public function get updateHunjieWindow() : *
      {
         return this._windowMap[UIConfig.UPDATE_HUNJIE_WINDOW];
      }
      
      public function showItemFlyAnimation(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = param1;
         _loc2_.mouseChildren = _loc2_.mouseEnabled = false;
         addChild(param1);
         var _loc3_:Point = this.menuPane.getItemBtnPoint();
         TweenLite.to(param1,2,{
            "x":_loc3_.x,
            "y":_loc3_.y,
            "onComplete":this.removeTmpItemIcon,
            "onCompleteParams":[_loc2_]
         });
      }
      
      private function showArrowLeftBtn() : void
      {
         this.leftBtn.visible = true;
      }
      
      public function showOldPlayerActivityWindow() : void
      {
         this.reverseDisplay(UIConfig.OLDPLAYER_ACTIVITY_WINDOW);
      }
      
      public function showRemitCopyWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         this.setDOShow(UIConfig.REMIT_COPY_WINDOW_F,true);
         if(this.remitCoypWindow)
         {
            this.remitCoypWindow.init(0);
         }
      }
      
      public function showQuickSaleWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         PopUpMananger.centerWindow(new QuickSaleWindow(),true);
      }
      
      public function showTreasureBoxWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.client.requestBaoxiangShow();
         this.reverseDisplay(UIConfig.TREASURE_BOX_WINDOW_F);
      }
      
      public function get guwanshouji() : *
      {
         return this._windowMap[UIConfig.GU_WAN_SHOU_JI_WINDOW_F];
      }
      
      public function alertInventoryFull() : void
      {
         if(API.dataCenter.isPackgeFull())
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
         }
      }
      
      public function get itemFrame() : *
      {
         return this._windowMap[UIConfig.ITEM_WINDOW2_F];
      }
      
      public function get friendWindow() : *
      {
         return this._windowMap[UIConfig.FRIEND_WINDOW];
      }
      
      private function __setXiuxingViewBarY(param1:ChatEvent) : void
      {
         if(this.xiuxingViewBar)
         {
            this.xiuxingViewBar.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - this._unitsHeight;
         }
         if(this.xianfaViewBar)
         {
            this.xianfaViewBar.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - 2 * this._unitsHeight;
         }
         if(this.weishoulaixiWindow)
         {
            this.weishoulaixiWindow.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - 3 * this._unitsHeight;
         }
         this.doLayoutLeftStringPane();
         this.updateTopActivityTogglePosition();
      }
      
      public function showEquipBaiLianWindow(param1:EqpData = null) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.showEquipStrengthWindowWithData(6,param1);
      }
      
      public function onGoldSoldReport(param1:Boolean, param2:int, param3:int, param4:Boolean) : void
      {
         var _loc6_:CueGird = null;
         var _loc5_:Object = new Object();
         _loc5_.isJingbi = param1;
         _loc5_.quantity = param2;
         _loc5_.value = param3;
         _loc5_.succ = param4;
         if(!this._recentReports)
         {
            this._recentReports = new Array();
         }
         if(this._recentReports.length > 3)
         {
            _loc6_ = this._recentReports.shift();
            CueManage.getInstance().delMsg(_loc6_.id);
         }
         _loc6_ = CueManage.getInstance().addMsg(CueGird.TYPE_GOLD_SOLD,_loc5_);
         this._recentReports.push(_loc6_);
      }
      
      private function clearHandler(param1:MouseEvent) : void
      {
         this.questLog.text = "";
      }
      
      public function showTipNoMPItems() : void
      {
         if(this._isShowTipNoMPItems)
         {
            this.showMessageTipPane2(MessageTipPane2.TYPE_MP_PILL_SHORTAGE);
            this.isShowTipNoMPItems = false;
            API.waiGuaHandler.autoBuyNiuNai();
         }
      }
      
      public function get singleModeCopyWindow() : *
      {
         return this._windowMap[UIConfig.SINGLE_MODECOPY_WINDOW_F];
      }
      
      public function showPetQianLiTiShengWindow(param1:*) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.PET_QIANLI_TISHENG_WINDOW,UIConfig.ITEM_WINDOW2_F);
         var _loc2_:* = this._windowMap[UIConfig.PET_QIANLI_TISHENG_WINDOW];
         _loc2_.showPanel(param1);
      }
      
      public function get suiShenPet() : *
      {
         return this._windowMap[UIConfig.SUI_SHEN_PET];
      }
      
      public function showProposalWindow2(param1:Object) : void
      {
         this.setDOShow(UIConfig.PROPOSAL2_WINDOW,true);
         if(this.proposalWindow2)
         {
            this.proposalWindow2.isProposa = true;
            this.proposalWindow2.setData(param1);
         }
      }
      
      public function get questItemHandWindow() : *
      {
         return this._windowMap[UIConfig.QUEST_ITEM_HAND_WINDOW];
      }
      
      public function get activityTaskWindow() : *
      {
         return this._windowMap[UIConfig.ACTIVITY_TASK_WINDOW];
      }
      
      public function get troopWindow() : *
      {
         return this._windowMap[UIConfig.TROOP_WINDOW];
      }
      
      public function showFamillyPetFinisheWindow(param1:int, param2:int, param3:int) : void
      {
         this.setDOShow(UIConfig.FAMILLY_PETFINISH_WINDOW,true);
         this.famillyPetFinishWindow.setTextData(param1,param2,param3);
         this.famillyPetFinishWindow.setLocationCenter(true,true);
      }
      
      public function showPrizeBoxPropWindow(param1:int, param2:ItemList) : void
      {
         this.setDOShow(UIConfig.PRIZEBOX_PROP_WINDOW,true);
         if(this.prizeBoxPropWindow)
         {
            this.prizeBoxPropWindow.setData(param1,param2);
         }
      }
      
      public function showMuYeZhanDouResultWindow() : void
      {
         this.reverseDisplay(UIConfig.MUYE_BATTLE_RESULT_WINDOW);
      }
      
      public function get guajiWindow() : *
      {
         return this._windowMap[UIConfig.GUA_JI_SETTING_WINDOW];
      }
      
      public function get storageWindow() : *
      {
         return this._windowMap[UIConfig.STORAGE_WINDOW2];
      }
      
      public function get coypWindow() : *
      {
         return this._windowMap[UIConfig.COPY_WINDOW];
      }
      
      public function showCommendTeacherOrPrentice(param1:Object, param2:int) : void
      {
         this.setDOShow(UIConfig.COMMEND_TEACHER_OR_PRENTECE_WINDOW,true);
         if(this.commendTeacherOrPrenteceWindow)
         {
            this.commendTeacherOrPrenteceWindow.init(param2);
            this.commendTeacherOrPrenteceWindow.setData(param1);
         }
      }
      
      public function removeQuestRightTips(param1:int, param2:int) : Boolean
      {
         var _loc4_:MessageTipPane2 = null;
         var _loc5_:int = 0;
         var _loc3_:Boolean = false;
         for each(_loc4_ in this.messageTipPane2s)
         {
            if(_loc4_.type == param1 && _loc4_.data.questId == param2 && contains(_loc4_))
            {
               _loc5_ = this.messageTipPane2s.indexOf(_loc4_);
               this.messageTipPane2s.splice(_loc5_,1);
               removeChild(_loc4_);
               _loc4_.removeData();
               _loc4_ = null;
               _loc3_ = true;
            }
         }
         return _loc3_;
      }
      
      public function get huSongQuestWindow() : *
      {
         return this._windowMap[UIConfig.HUSONGQUEST_WINDOW];
      }
      
      public function showMessageTipPane2(param1:int, param2:* = null) : void
      {
         var _loc4_:MessageTipPane2 = null;
         if(KuaFuManager.getInstance().isInKuaFuBattle)
         {
            return;
         }
         if(param1 != MessageTipPane2.TYPE_ACCEPT_QUEST && param1 != MessageTipPane2.TYPE_FINISH_QUEST && param1 != MessageTipPane2.TYPE_GET_EQUIP && param1 != MessageTipPane2.TYPE_NEW_SKILL && param1 != MessageTipPane2.TYPE_SKILL_LEVEL_UP && param1 != MessageTipPane2.TYPE_LING_JIANG && param1 != MessageTipPane2.TYPE_GET_BI_GUAN_SHOW_YI && param1 != MessageTipPane2.TYPE_ZQ_FULL && param1 != MessageTipPane2.TYPE_BAG_FULL && param1 != MessageTipPane2.TYPE_CHAR_POINTS && param1 != MessageTipPane2.TYPE_HP_PILL_SHORTAGE && param1 != MessageTipPane2.TYPE_MP_PILL_SHORTAGE)
         {
            if(this.shownMessageTipPane2Types[param1])
            {
               return;
            }
            this.shownMessageTipPane2Types[param1] = true;
         }
         for each(_loc4_ in this.messageTipPane2s)
         {
            if(_loc4_.type == param1 && _loc4_.data == param2)
            {
               return;
            }
         }
         if(param1 == MessageTipPane2.TYPE_SKILL_LEVEL_UP)
         {
            _loc4_ = this.getSkillMessageTipPane2(param1,param2);
            if(_loc4_)
            {
               return;
            }
         }
         var _loc3_:MessageTipPane2 = new MessageTipPane2();
         _loc3_.setData(param1,param2);
         _loc3_.x = Config.STAGE_WIDTH - _loc3_.width;
         _loc3_.y = this.smallMapWindow.height + 70;
         _loc3_.addEventListener(MessageTipPane2Event.CLOSE_PANE,this.__closeMessageTipPane2,false,0,true);
         addChild(_loc3_);
         this.messageTipPane2s.push(_loc3_);
      }
      
      public function get selectInfoWindow() : *
      {
         return this._windowMap[UIConfig.SELECT_INFO_WINDOW];
      }
      
      public function get commendTeacherOrPrenteceWindow() : *
      {
         return this._windowMap[UIConfig.COMMEND_TEACHER_OR_PRENTECE_WINDOW];
      }
      
      public function showMuYeRuleWindow() : void
      {
         this.reverseDisplay(UIConfig.MUYE_BATTLE_RULE_WINDOW);
      }
      
      public function addAutoConsumeBuff(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:String = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         if(param2 > 0)
         {
            _loc4_ = StringTool.getItemStringObject(param1).name;
            _loc5_ = StringTool.getItemStringObject(param1);
            _loc6_ = PicTool.getItemPic(param1);
            _loc7_ = {
               "type":BuffPane.TYPE_ITEM,
               "skillId":param1,
               "name":_loc4_,
               "remainTime":param2,
               "totalTime":param3,
               "desc":_loc5_.buffDesc,
               "icon":_loc6_
            };
            this.buffPanel.autoRemove = true;
            this.buffPanel.addBuff(_loc7_);
         }
         else
         {
            this.buffPanel.removeBuff(param1);
         }
      }
      
      public function get kuaiSuShengJieWindow() : *
      {
         return this._windowMap[UIConfig.EQUIPJINJIE_WINDOW];
      }
      
      public function get troopHPPane() : *
      {
         return this._windowMap[UIConfig.TROOP_HP_PANE_F];
      }
      
      public function showStoneCarryWindow(param1:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.STONE_CARRY_WINDOW,UIConfig.ITEM_WINDOW2_F);
         this.stoneCarryWindow.setData(param1);
      }
      
      public function addFamilyFlagBuff(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(param1.level > 0)
         {
            _loc2_ = PicTool.getJiaHuiPic(param1.style);
            _loc3_ = 60 * 60 * 24 * 365;
            _loc4_ = {
               "type":BuffPane.TYPE_FAMILY,
               "skillId":0,
               "name":param1.name,
               "remainTime":_loc3_,
               "totalTime":_loc3_,
               "desc":FamillyManager.getInstance().getJiaHuiJiaChengString(param1.level),
               "icon":_loc2_
            };
            this.buffPanel.autoRemove = false;
            this.buffPanel.addBuff(_loc4_);
         }
         else
         {
            this.buffPanel.removeBuff(0);
         }
      }
      
      public function getJingmaiSource() : JingMaiSource
      {
         return JingMaiSource.getInstance();
      }
      
      public function showMyStallWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.MY_STALL_WINDOW,UIConfig.ITEM_WINDOW2_F);
         this.myStallWindow.showView(true);
      }
      
      public function showAuctionWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.AUCTION_WINDOW,UIConfig.ITEM_WINDOW2_F);
      }
      
      public function showAuctionBidWindow(param1:AuctionLotInfo) : void
      {
         var _loc2_:* = null;
         this.setDOShow(UIConfig.AUCTION_BID_WINDOW,true);
         if(this.auctionBidWindow)
         {
            if(this.auctionWindow)
            {
               this.auctionWindow.subWindow = this.auctionBidWindow;
               this.auctionBidWindow.parentWindow = this.auctionWindow;
            }
            this.auctionBidWindow.setData(param1);
            if(this.auctionWindow && Boolean(this.auctionWindow.parent))
            {
               _loc2_ = this.auctionWindow.getBidWindowPosition();
               this.auctionBidWindow.x = _loc2_.x;
               this.auctionBidWindow.y = _loc2_.y;
            }
            if(this.auctionWindow && contains(this.auctionWindow))
            {
               DepthManager.bringToTop(this.auctionBidWindow,getChildIndex(this.auctionWindow) + 2);
               if(contains(this.auctionBidWindow))
               {
                  setChildIndex(this.auctionBidWindow,numChildren - 1);
               }
            }
            else
            {
               DepthManager.bringToTop(this.auctionBidWindow,numChildren - 1);
            }
         }
      }
      
      public function setDOShow2(param1:DisplayObject, param2:Boolean) : void
      {
         var _loc3_:int = 0;
         if(param2)
         {
            _loc3_ = contains(this.scrolledAnnouncePane) ? getChildIndex(this.scrolledAnnouncePane) : numChildren - 1;
            if(contains(param1))
            {
               _loc3_ = !(param1 is ButtonsWindow) ? _loc3_ : getChildIndex(this.menuPane) + 1;
               DepthManager.bringToTop(param1,_loc3_);
            }
            else
            {
               if(param1 is DetailsWindow)
               {
                  this.detailsWindow.positionWindow();
               }
               addChildAt(param1,_loc3_);
            }
         }
         else if(contains(param1))
         {
            removeChild(param1);
         }
      }
      
      public function get worldMap() : *
      {
         return this._windowMap[UIConfig.WORLD_MAP_2];
      }
      
      public function get myStallWindow() : *
      {
         return this._windowMap[UIConfig.MY_STALL_WINDOW];
      }
      
      public function get auctionWindow() : *
      {
         return this._windowMap[UIConfig.AUCTION_WINDOW];
      }
      
      public function get auctionBidWindow() : *
      {
         return this._windowMap[UIConfig.AUCTION_BID_WINDOW];
      }
      
      public function showWeddingWindow() : void
      {
         this.setDOShow(UIConfig.WEDDING_WINDOW,true);
         if(this.weddingWindow)
         {
            this.weddingWindow.setData();
         }
      }
      
      public function showXiLianWindow(param1:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.XILIAN_WINDOW,UIConfig.ITEM_WINDOW2_F);
         if(this.xiLianWindow)
         {
            this.xiLianWindow.setData(param1);
         }
      }
      
      public function get dailyQuestWidow() : *
      {
         return this._windowMap[UIConfig.DAILY_QUEST_WINDOW];
      }
      
      public function get distilZQWindow() : *
      {
         return this._windowMap[UIConfig.DISTIL_ZQ_WINDOW];
      }
      
      public function showStallWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.setDOShow(UIConfig.OTHER_STALL_WINDOW,true);
         this.stallWindow.showView(false);
      }
      
      public function addBuyWindow(param1:CashItemInfo) : void
      {
         API.client.requestCashMoney();
         var _loc2_:ItemData = ItemFactory.createSingleItem(param1.itemid);
         _loc2_.cashItemInfo = param1;
         PopUpMananger.centerWindow(this.createWindow(UIConfig.BUY_EQP_WINDOW_F),true);
         this.gouMaiWindow.setData(_loc2_);
      }
      
      public function showSelectGiftWindow(param1:Object, param2:Boolean) : void
      {
         API.dataCenter.selectGiftItem = param1;
         API.dataCenter.selectGiftItemType = param2;
         if(this.selectGiftWindow)
         {
            this.setDOShow(UIConfig.SELECT_GIFT_WINDOW,false);
         }
         this.setDOShow(UIConfig.SELECT_GIFT_WINDOW,true);
         this.selectGiftWindow.setData(param1,param2);
      }
      
      public function showProposalWindowAndItemWindow() : void
      {
         this.centerTwoWindow(UIConfig.PROPOSAL_WINDOW,UIConfig.ITEM_WINDOW2_F);
      }
      
      public function get weddingWindow() : *
      {
         return this._windowMap[UIConfig.WEDDING_WINDOW];
      }
      
      public function get rankWindow2() : *
      {
         return this._windowMap[UIConfig.RANK_WINDOW_2];
      }
      
      public function get marryCanJiaWindow() : *
      {
         return this._windowMap[UIConfig.MARRY_CANJIA_WINDOW];
      }
      
      public function get otherSkillWindow() : *
      {
         return this._windowMap[UIConfig.OTHER_SKILL_WINDOW];
      }
      
      public function showGetEquipTip(param1:Object) : void
      {
         var _loc2_:EqpData = null;
         var _loc3_:EqpData = null;
         var _loc4_:Boolean = false;
         if(param1 && ItemType.isItemAPlayerZhuangBei(param1.id) && !ItemType.isItemAKunChong(param1.id))
         {
            _loc2_ = param1 as EqpData;
            if(param1.isFitMe())
            {
               _loc3_ = API.dataCenter.getEquipedItemById(param1.id);
               _loc4_ = false;
               if(_loc3_)
               {
                  if(_loc2_.stage > _loc3_.stage)
                  {
                     _loc4_ = true;
                  }
                  else if(_loc2_.stage == _loc3_.stage)
                  {
                     if(_loc2_.aptitude > _loc3_.aptitude)
                     {
                        _loc4_ = true;
                     }
                     else if(_loc2_.aptitude == _loc3_.aptitude)
                     {
                        if(_loc2_.strengthLevel > _loc3_.strengthLevel)
                        {
                           _loc4_ = true;
                        }
                     }
                  }
               }
               else
               {
                  _loc4_ = true;
               }
               if(_loc4_)
               {
                  this.showMessageTipPane2(MessageTipPane2.TYPE_GET_EQUIP,param1);
               }
            }
         }
      }
      
      public function get lingquShouyi() : *
      {
         return this._windowMap[UIConfig.LINGQU_BIGUAN_SHOUYI];
      }
      
      public function get shopWindow() : *
      {
         return this._windowMap[UIConfig.SHOP_WINDOW2_F];
      }
      
      public function showBailianWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         this.reverseDisplay(UIConfig.BAI_LIAN_WINDOW_F);
      }
      
      public function showAcceptPrenticeOrTeacherWindow(param1:int) : void
      {
         this.centerTwoWindow(UIConfig.FRIEND_WINDOW,UIConfig.ACCEPTPRENTECE_OR_TEACHER_WINDOW);
         if(this.friendWindow)
         {
            this.friendWindow.setType(FriendWindow2.TYPE_TEACHER_PRENTICE);
         }
         if(this.acceptPrenticeOrTeacherWindow)
         {
            this.acceptPrenticeOrTeacherWindow.init(param1);
            this.acceptPrenticeOrTeacherWindow.setData();
         }
      }
      
      public function setRemitMapWindowVisible(param1:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         PopUpMananger.centerWindow(this.createWindow(UIConfig.REMIT_MAP_WINDOW_F),true);
         if(contains(this.remitMapWindow))
         {
            this.remitMapWindow.setData(param1);
         }
      }
      
      public function get selectPlayerWindowInChatPane() : *
      {
         return this._windowMap[UIConfig.SELECT_PLAYER_1];
      }
      
      public function get tradeWindow() : *
      {
         return this._windowMap[UIConfig.TRADE_WINDOW_F];
      }
      
      public function set isShowTipNoHPItems(param1:Boolean) : void
      {
         this._isShowTipNoHPItems = param1;
      }
      
      public function showWorldMap() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.WORLD_MAP_2);
      }
      
      public function showBiguanWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.BI_GUAN_WINDOW_F);
      }
      
      public function get copyFinishWindow() : *
      {
         return this._windowMap[UIConfig.COPY_FINISH_WINDOW_F];
      }
      
      public function onOpenPvp_warfieldStat(param1:int, param2:String, param3:int) : void
      {
         if(KuaFuManager.getInstance().isInKuaFuBattle)
         {
            this.reverseDisplay(UIConfig.SHOW_SHENQI_PVP_TIME);
            KuaFuManager.getInstance().onOpenPvp_warfieldStat(param1,param2,param3);
         }
         else
         {
            this.setDOShow(UIConfig.SHOW_SHENQI_PVP_TIME,true);
            this.showShenqiPvpTime.x = 20;
            this.showShenqiPvpTime.y = this.charactorInfoPane.y + this.charactorInfoPane.height;
            this.showShenqiPvpTime.setData(param1,param2,param3);
            this.applyTopActivityCollapsedState();
         }
      }
      
      public function showSKILLWINDWOTab4() : void
      {
         this.reverseDisplay(UIConfig.SKILL_WINDOW_F);
         if(this.skillWindow)
         {
            this.skillWindow.initData4(true);
         }
      }
      
      public function showTiwenWindow2(param1:int) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.setDOShow(UIConfig.XIUXING_TIWEN_WINDOW2,true);
         if(this.tiwenWindow2)
         {
            this.tiwenWindow2.setData(param1);
         }
      }
      
      public function showLeftCountDownView(param1:int, param2:int) : void
      {
         this.setDOShow(UIConfig.SHOW_LINGDANG_ZHANCHANG_TIME,true);
         this.showLingdangZhanchangTime.x = 20;
         this.showLingdangZhanchangTime.y = this.charactorInfoPane.y + this.charactorInfoPane.height;
         this.showLingdangZhanchangTime.setCountDownTime(param1,param2);
         this.applyTopActivityCollapsedState();
      }
      
      public function setKeyboardWindowvisible() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.keyboardFrame && contains(this.keyboardFrame))
         {
            this.keyboardFrame.tryClose();
         }
         else
         {
            this.reverseDisplay(UIConfig.KEYBOARD_FRAME_F);
         }
      }
      
      public function get bailianWindow() : *
      {
         return this._windowMap[UIConfig.BAI_LIAN_WINDOW_F];
      }
      
      public function get acceptPrenticeOrTeacherWindow() : *
      {
         return this._windowMap[UIConfig.ACCEPTPRENTECE_OR_TEACHER_WINDOW];
      }
      
      public function centerTwoWindow(param1:String, param2:String) : void
      {
         this.setDOShow(param2,true);
         this.setDOShow(param1,true);
         var _loc3_:MWindow = this._windowMap[param1];
         var _loc4_:MWindow = this._windowMap[param2];
         var _loc5_:int = 0;
         var _loc6_:Number = 0;
         var _loc7_:Number = 0;
         _loc4_.subWindow = _loc3_;
         _loc3_.parentWindow = _loc4_;
         _loc3_.setLocationCenter(false,true);
         _loc4_.y = _loc3_.y;
         _loc6_ = _loc3_.width + _loc4_.width + 1;
         _loc7_ = Config.STAGE_WIDTH - _loc6_;
         _loc3_.x = _loc7_ > 0 ? _loc7_ / 2 : 0;
         _loc4_.x = _loc3_.x + _loc3_.width + 1;
         if(param1 == UIConfig.AUCTION_WINDOW && param2 == UIConfig.ITEM_WINDOW2_F)
         {
            _loc5_ = 10;
            if(_loc6_ > Config.STAGE_WIDTH)
            {
               _loc4_.x = Math.max(_loc5_,Config.STAGE_WIDTH - _loc4_.width - _loc5_);
               _loc3_.x = _loc4_.x - _loc3_.width - 1;
            }
         }
      }
      
      private function __dropEquip(param1:int) : void
      {
         var _loc2_:ItemEvent = null;
         if(param1 == MDialog.OK)
         {
            _loc2_ = new ItemEvent(ItemEvent.ITEM_DROP);
            _loc2_.category = ItemType.EQUIPPED;
            _loc2_.src = this.dragManager.dragData.position;
            _loc2_.dropCount = 1;
            dispatchEvent(_loc2_);
         }
         this.dragManager.removeDragData();
      }
      
      private function clickHandler(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         _loc2_.selected = !_loc2_.selected;
         if(_loc2_.selected)
         {
            _loc2_.text = "stop";
            WaiGuaHandler.getInstance().start(QuestInfoData.DAILY_QUEST);
         }
         else
         {
            _loc2_.text = "start";
            WaiGuaHandler.getInstance().stop(QuestInfoData.DAILY_QUEST);
         }
      }
      
      public function showDuiHuanWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.DUIHUAN_WINDOW);
      }
      
      public function showRenJuDuiHuanWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.RENJU_DUIHUAN_WINDOW);
      }
      
      public function showRenJuKaiGuangWindow(param1:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.RENJU_KAIGUANG_WINDOW,UIConfig.ITEM_WINDOW2_F);
         if(this.renJuKaiGuangWindow)
         {
            this.renJuKaiGuangWindow.setData(param1);
         }
      }
      
      private function onClickRightBtn(param1:MouseEvent) : void
      {
         this.leftBtn.visible = false;
         this.rightBtn.visible = false;
         var _loc2_:Number = this.chatPane.x + this.chatPane.chatBg.width + 2;
         TweenLite.to(this.chatPane,0.5,{
            "x":_loc2_,
            "y":this.chatPane.y,
            "onComplete":this.showArrowLeftBtn
         });
         Config.openDebugTrace = false;
      }
      
      public function get refreshWindow() : *
      {
         return this._windowMap[UIConfig.REFRESH_WINDOW];
      }
      
      public function get setPasswordPane1() : *
      {
         return this._windowMap[UIConfig.SETPASSWORD_PANE1];
      }
      
      public function get faceWindow() : *
      {
         return this._windowMap[UIConfig.FACE_WINDOW];
      }
      
      public function setCashShopVisible(param1:int = 0) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(Config.FORBID_XIAOFEI)
         {
            API.ui.addNotice(CN.ZAN_SHI_WEI_KAI_FANG);
            return;
         }
         this.reverseDisplay(UIConfig.CASH_SHOP_WINDOW2_F);
         if(this.cashShopWindow && contains(this.cashShopWindow))
         {
            this.cashShopWindow.init(param1);
            this.cashShopWindow.resetScrollPanePosition();
            this.cashShopWindow.requestCashMoney();
         }
      }
      
      public function createCharFail(param1:String) : void
      {
         MDialog.showMessageDialog(param1,stage);
      }
      
      public function showCopyWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         this.reverseDisplay(UIConfig.COPY_WINDOW);
      }
      
      public function reverseDisplay2(param1:*) : void
      {
         var _loc2_:int = 0;
         if(param1)
         {
            if(contains(param1))
            {
               this.removeWindow(param1);
            }
            else
            {
               _loc2_ = getChildIndex(this.scrolledAnnouncePane);
               addChildAt(param1,_loc2_);
            }
         }
      }
      
      private function __removeTransparentSprite(param1:UIMainEvent) : void
      {
         if(this.transparentSprite != null && contains(this.transparentSprite))
         {
            removeChild(this.transparentSprite);
            this.transparentSprite = null;
         }
      }
      
      public function showMarryHongBaoWindow() : void
      {
         this.reverseDisplay(UIConfig.MARRY_HONGBAO_WINDOW);
      }
      
      public function showEquipUpgradeWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.equipUpgrageWindow)
         {
            this.deleteTwoWindow(UIConfig.JI_NENG_COMPOSITE_WINDOW,UIConfig.ITEM_WINDOW2_F);
         }
         else
         {
            if(this.itemFrame && Boolean(this.itemFrame.subWindow))
            {
               this.itemFrame.subWindow.onCloseBtnClick(null);
            }
            this.centerTwoWindow(UIConfig.JI_NENG_COMPOSITE_WINDOW,UIConfig.ITEM_WINDOW2_F);
            this.equipUpgrageWindow.init();
         }
      }
      
      public function onNPCTalkGeneral(param1:int, param2:String, param3:Object) : void
      {
         this.closeNPCWindow();
         this.questDialog = QuestDialog.showDialog(param1,param2,param3);
      }
      
      public function resize() : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < numChildren)
         {
            _loc3_ = getChildAt(_loc1_);
            if(_loc3_ is ChatPane)
            {
               this.chatPane.x = this.chatPane.x;
               this.chatPane.y = Config.STAGE_HEIGHT - 266;
            }
            else if(_loc3_ == this.leftBtn)
            {
               this.leftBtn.x = 1;
               this.leftBtn.y = Config.STAGE_HEIGHT - 66;
            }
            else if(_loc3_ == this.rightBtn)
            {
               this.rightBtn.x = 1;
               this.rightBtn.y = Config.STAGE_HEIGHT - 66;
            }
            else if(_loc3_ == this.topActivityHideBtn || _loc3_ == this.topActivityShowBtn)
            {
               this.updateTopActivityTogglePosition();
            }
            else if(_loc3_ is MenuPane)
            {
               this.menuPane.x = Config.STAGE_WIDTH - this.menuPane.width >> 1;
               this.menuPane.y = Config.STAGE_HEIGHT - this.menuPane.height;
            }
            else if(_loc3_ is CuePane)
            {
               this.cuePane.x = Config.STAGE_WIDTH - this.cuePane.width >> 1;
               this.cuePane.y = 100;
            }
            else if(_loc3_ is SmallMapWindow)
            {
               this.smallMapWindow.x = Config.STAGE_WIDTH - this.smallMapWindow.width;
               this.smallMapWindow.y = 0;
            }
            else if(_loc3_ is QuestTrackerWindow)
            {
               this.questTrackerWindow.x = Config.STAGE_WIDTH - this.questTrackerWindow.width;
               this.questTrackerWindow.y = this.smallMapWindow.height + 5;
               this.positionBountyTrackerWindow();
            }
            else if(_loc3_ is BountyTrackerWindow)
            {
               this.positionBountyTrackerWindow();
            }
            else if(_loc3_ is NoticePnl)
            {
               this.noticePnl.x = Config.STAGE_WIDTH - 250;
               this.noticePnl.y = Config.STAGE_HEIGHT - 125;
            }
            else if(_loc3_ is ScrolledAnnouncePane)
            {
               this.scrolledAnnouncePane.position();
            }
            else if(_loc3_ is MapNamePane)
            {
               this.mapNamePane.x = Config.STAGE_WIDTH - this.mapNamePane.width >> 1;
            }
            else if(_loc3_ is PrizeViewBar)
            {
               this.prizeViewBar.x = Config.STAGE_WIDTH - this.prizeViewBar.width >> 1;
               this.prizeViewBar.y = Config.STAGE_HEIGHT - 140;
            }
            else if(_loc3_ is DetailsWindow)
            {
               this.detailsWindow.positionWindow();
            }
            else if(_loc3_ is MessageTipPane2)
            {
               _loc3_.x = Config.STAGE_WIDTH - _loc3_.width;
            }
            else if(_loc3_ is PopupTipPane)
            {
               _loc3_.x = Config.STAGE_WIDTH - _loc3_.width;
               _loc3_.y = Config.STAGE_HEIGHT - _loc3_.height;
            }
            else if(_loc3_ is GuideTipPane)
            {
               _loc3_.setLocationCenter(true,false);
               _loc3_.y = Config.STAGE_HEIGHT - 180 - _loc3_.height;
            }
            else if(!(_loc3_ is ButtonsWindow))
            {
               if(_loc3_ is ShowShenQiPvpTime)
               {
                  _loc3_.x = 20;
                  _loc3_.y = this.charactorInfoPane.y + this.charactorInfoPane.height;
                  this.updateTopActivityTogglePosition();
               }
               else if(_loc3_ is SingleModeCopyWindow)
               {
                  _loc3_.x = 20;
                  _loc3_.y = this.charactorInfoPane.y + this.charactorInfoPane.height;
               }
               else if(_loc3_ is TowerChallengeHud)
               {
                  _loc3_.x = 20;
                  _loc3_.y = this.charactorInfoPane.y + this.charactorInfoPane.height;
               }
               else if(_loc3_ is XiuxingViewBar)
               {
                  this.xiuxingViewBar.x = 6;
                  this.xiuxingViewBar.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - this._unitsHeight;
               }
               else if(_loc3_ is XianfaViewBar)
               {
                  this.xianfaViewBar.x = 6;
                  this.xianfaViewBar.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - 2 * this._unitsHeight;
               }
               else if(_loc3_ is WeishoulaixiWindow)
               {
                  this.weishoulaixiWindow.x = 6;
                  this.weishoulaixiWindow.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - 3 * this._unitsHeight;
                  this.doLayoutLeftStringPane();
               }
               else if(_loc3_ is GuoQingLiBaoWindow)
               {
                  this.guoqinglibaoWindow.x = 6;
                  this.guoqinglibaoWindow.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - 3 * this._unitsHeight;
                  this.doLayoutLeftStringPane();
               }
               else if(_loc3_ is MWindow && _loc3_ != this.troopWindow && _loc3_ != this.famillyBossPrizeTip)
               {
                  _loc3_.resize();
               }
            }
            _loc1_++;
         }
         PopUpMananger.resize();
         FriendChatManage.getInstance().resize();
         NoticeMidWindow.getInstance().position();
         NoticeMidWindow.getInstanceCopyRed().position();
         this.messageTipContainer.x = Config.STAGE_WIDTH * 3 / 5;
         this.messageTipContainer.y = Config.STAGE_HEIGHT * 3 / 5;
         _loc1_ = 0;
         while(_loc1_ < numChildren)
         {
            _loc2_ = getChildAt(_loc1_);
            if(_loc2_ is MWindow && this.windows.indexOf(_loc2_.windowName) != -1)
            {
               _loc2_.resize();
            }
            _loc1_++;
         }
         HuSongQuestManager.getInstance().resizePosition();
         JueDouManager.getInstance().resizePosition();
      }
      
      public function removeGuoQingLiBaoWindow() : void
      {
         this.setDOShow(UIConfig.GUOQING_LIBAO_WINDOW,false);
         this.doLayoutLeftStringPane();
      }
      
      public function showRefreshWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         PopUpMananger.centerWindow(this.createWindow(UIConfig.REFRESH_WINDOW),true);
      }
      
      public function removeSkillUpdateRightTips(param1:int, param2:int) : void
      {
         var _loc3_:MessageTipPane2 = null;
         var _loc4_:int = 0;
         for each(_loc3_ in this.messageTipPane2s)
         {
            if(_loc3_.type == param1 && _loc3_.data == param2 && contains(_loc3_))
            {
               _loc4_ = this.messageTipPane2s.indexOf(_loc3_);
               this.messageTipPane2s.splice(_loc4_,1);
               removeChild(_loc3_);
               _loc3_.removeData();
               _loc3_ = null;
            }
         }
      }
      
      public function showPetInfoWindow(param1:Object) : void
      {
         this.setDOShow(UIConfig.PET_INFO_WINDOW,true);
         this.petInfoWindow.petData = param1;
      }
      
      public function showXianfaClewWindow(param1:Object) : void
      {
         this.setDOShow(UIConfig.XIANFA_OK_WINDOW,true);
         if(this.xianfaClewWindow)
         {
            this.xianfaClewWindow.setData(param1);
         }
      }
      
      public function get enlargeWindow() : *
      {
         return this._windowMap[UIConfig.ENLARGE_WINDOW_F];
      }
      
      public function get stoneWindow() : *
      {
         return this._windowMap[UIConfig.STONE_WINDOW];
      }
      
      public function showEnlargeWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         PopUpMananger.centerWindow(this.createWindow(UIConfig.ENLARGE_WINDOW_F),true);
      }
      
      public function get lingHuaWindow() : *
      {
         return this._windowMap[UIConfig.LINGHUA_WINDOW];
      }
      
      public function get renJuKaiGuangWindow() : *
      {
         return this._windowMap[UIConfig.RENJU_KAIGUANG_WINDOW];
      }
      
      public function showStoneWindowWithType(param1:int) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.STONE_WINDOW,UIConfig.ITEM_WINDOW2_F);
         this.stoneWindow.init(param1);
      }
      
      public function showEquipRepairWindow(param1:int, param2:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.EQUIP_REPAIR_WINDOW,UIConfig.ITEM_WINDOW2_F);
         var _loc3_:* = this._windowMap[UIConfig.EQUIP_REPAIR_WINDOW];
         _loc3_.init(param1,param2);
      }
      
      public function showLingHuaWindow(param1:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.LINGHUA_WINDOW,UIConfig.ITEM_WINDOW2_F);
         if(this.lingHuaWindow)
         {
            this.lingHuaWindow.setData(param1);
         }
      }
      
      public function get xiLianWindow() : *
      {
         return this._windowMap[UIConfig.XILIAN_WINDOW];
      }
      
      public function get petInfoWindow() : *
      {
         return this._windowMap[UIConfig.PET_INFO_WINDOW];
      }
      
      private function __textInputChange(param1:Event) : void
      {
         var _loc2_:TextField = param1.currentTarget as TextField;
         if(int(_loc2_.text) > this.dragManager.dragData.count)
         {
            _loc2_.text = this.dragManager.dragData.count.toString();
         }
      }
      
      public function get eliteCopyWindow() : *
      {
         return this._windowMap[UIConfig.ELITE_COPY_WINDOW_F];
      }
      
      public function get buttonsWindow() : *
      {
         return this._windowMap[UIConfig.BUTTONS_WINDOW_F];
      }
      
      public function showHuSongQuestWindow(param1:Boolean) : void
      {
         this.setDOShow(UIConfig.HUSONGQUEST_WINDOW,param1);
      }
      
      public function showButtonsWindow(param1:int, param2:int, param3:Boolean) : void
      {
         if(this.buttonWindowState != param3)
         {
            this.setDOShow(UIConfig.BUTTONS_WINDOW_F,param3);
            this.buttonWindowState = param3;
         }
         if(param3)
         {
            this.buttonsWindow.x = param1;
            this.buttonsWindow.y = param2;
         }
      }
      
      public function bringMWindowToTop(param1:*) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(param1.parent is UIMain2)
         {
            _loc2_ = getChildIndex(this.scrolledAnnouncePane);
            _loc3_ = Math.max(0,_loc2_ - 2);
            if(param1.parentWindow && contains(param1.parentWindow))
            {
               setChildIndex(param1.parentWindow,_loc3_);
               setChildIndex(param1,_loc3_ + 1);
               return;
            }
            if(param1.subWindow && contains(param1.subWindow))
            {
               setChildIndex(param1,_loc3_);
               setChildIndex(param1.subWindow,_loc3_ + 1);
               return;
            }
            if(param1 is WorldMap2 && this.remitMapWindow && contains(this.remitMapWindow))
            {
               _loc2_ = getChildIndex(this.remitMapWindow.parent);
               DepthManager.bringToTop(param1,_loc2_);
            }
            else
            {
               _loc2_ = getChildIndex(this.scrolledAnnouncePane);
               DepthManager.bringToTop(param1,_loc2_);
            }
         }
         else
         {
            DepthManager.bringToTop(param1);
         }
      }
      
      public function get twoPasswordSayWindow() : *
      {
         return this._windowMap[UIConfig.TWOPASSWORD_SAY_WINDOW];
      }
      
      public function get famillyBossPrizeTip() : *
      {
         return this._windowMap[UIConfig.FAMILLY_BOSSPRIZETIP_WINDOW];
      }
      
      public function get shuangxiuWindow() : *
      {
         return this._windowMap[UIConfig.SHUANG_XIU_WINDOW_F];
      }
      
      public function get gouYuCarryWindow() : *
      {
         return this._windowMap[UIConfig.GOUYU_CARRY_WINDOW];
      }
      
      public function get xianfaViewBar() : *
      {
         return this._windowMap[UIConfig.XIANFA_VIEW_BAR_WINDOW];
      }
      
      public function showAgreestToturWindow(param1:Object, param2:int) : void
      {
         this.setDOShow(UIConfig.AGREEST_TOTUR_WINDOW,true);
         if(this.agreestToturWindow)
         {
            this.agreestToturWindow.setData(param1,param2);
         }
      }
      
      public function showReputeShopWindow() : void
      {
         this.reverseDisplay(UIConfig.REPUTE_SHOP_WINDOW);
      }
      
      public function showMapNamePane() : void
      {
         if(!this.mapNamePane)
         {
            this.mapNamePane = new MapNamePane();
            this.mapNamePane.isDrag = false;
         }
         this.mapNamePane.setData();
         this.mapNamePane.x = Config.STAGE_WIDTH - this.mapNamePane.width >> 1;
         this.mapNamePane.y = 150;
         if(!this.mapNamePane.hasEventListener(MapNamePaneEvent.REMOVE_PANE))
         {
            this.mapNamePane.addEventListener(MapNamePaneEvent.REMOVE_PANE,this.removeMapNamePane);
         }
         this.setDOShow(this.mapNamePane.windowName,true);
         if(this.worldMap)
         {
            this.worldMap.anchorPiont();
         }
      }
      
      public function showTakePrizeWindow() : void
      {
         this.reverseDisplay(UIConfig.TAKE_PRIAE_WINDOW);
      }
      
      public function get charWindow() : *
      {
         return this._windowMap[UIConfig.CHAR_WINDOW_F];
      }
      
      private function getMessageTipPane2(param1:int) : MessageTipPane2
      {
         var _loc2_:int = int(this.messageTipPane2s.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.messageTipPane2s[_loc3_].type == param1)
            {
               return this.messageTipPane2s[_loc3_];
            }
            _loc3_++;
         }
         return null;
      }
      
      public function get prizeWindow() : *
      {
         return this._windowMap[UIConfig.PRIZE_WINDOW_F];
      }
      
      public function addStoneMergeBuff(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         if(param2 > 0)
         {
            _loc4_ = PicTool.getItemPic(param1);
            _loc5_ = {
               "type":BuffPane.TYPE_SKILL,
               "skillId":param1,
               "name":StringTool.getItemString(param1),
               "remainTime":param2,
               "totalTime":param3,
               "desc":StringTool.getItemString(param1,"desc"),
               "icon":_loc4_
            };
            this.buffPanel.autoRemove = true;
            this.buffPanel.addBuff(_loc5_);
            EquipManager.getInstance().enableMergeStone = true;
         }
         else
         {
            this.buffPanel.removeBuff(0);
            EquipManager.getInstance().enableMergeStone = false;
         }
      }
      
      public function showYuLianJinJieWindow(param1:int, param2:Object = null) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(SwitchController.onAndOffYulianjinjieWindow())
         {
            return;
         }
         var _loc3_:* = this._windowMap[UIConfig.YU_LIAN_JIN_JIW_WINDOW];
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.YU_LIAN_JIN_JIW_WINDOW,UIConfig.ITEM_WINDOW2_F);
         _loc3_ = this._windowMap[UIConfig.YU_LIAN_JIN_JIW_WINDOW];
         _loc3_.showWindow(param1,param2);
      }
      
      private function removeMapNamePane(param1:MapNamePaneEvent) : void
      {
         this.setDOShow(this.mapNamePane.windowName,false);
      }
      
      public function get remitMapWindow() : *
      {
         return this._windowMap[UIConfig.REMIT_MAP_WINDOW_F];
      }
      
      public function showGuoQingLiBaoWindow(param1:int) : void
      {
         var _loc2_:Array = [];
         var _loc3_:Object = {};
         _loc3_["desc"] = LangUtil.get("GUOQING_LIBAO_WINDOW_TIP_1");
         _loc3_["time"] = param1;
         _loc2_.push(_loc3_);
         this.setDOShow(UIConfig.GUOQING_LIBAO_WINDOW,false);
         this.setDOShow(UIConfig.GUOQING_LIBAO_WINDOW,true);
         if(this.guoqinglibaoWindow)
         {
            this.guoqinglibaoWindow.setData(_loc2_);
         }
         this.resizePos();
      }
      
      public function showMarryCanJiaWindow(param1:Boolean) : void
      {
         this.setDOShow(UIConfig.MARRY_CANJIA_WINDOW,param1);
      }
      
      private function timeoutPopupTip() : void
      {
         var _loc1_:MWindow = null;
         if(this._popupTipData.hasOwnProperty("url") && this._popupTipData.hasOwnProperty("content") && this._popupTipData.content != null && this._popupTipData.content != undefined && this._popupTipData.content.length > 0)
         {
            if(this._windowMap[UIConfig.POPUP_TIP_PANE])
            {
               this._windowMap[UIConfig.POPUP_TIP_PANE].onCloseBtnClick(null);
            }
            _loc1_ = this.createWindow(UIConfig.POPUP_TIP_PANE);
            _loc1_.x = Config.STAGE_WIDTH - _loc1_.width;
            _loc1_.y = Config.STAGE_HEIGHT;
            _loc1_.setData(this._popupTipData);
            this.setDOShow2(_loc1_,true);
            DepthManager.bringToTop(_loc1_);
            TweenLite.to(_loc1_,1,{"y":Config.STAGE_HEIGHT - _loc1_.height});
         }
      }
      
      public function get setPasswordPane2() : *
      {
         return this._windowMap[UIConfig.SETPASSWORD_PANE2];
      }
      
      public function showLeaveWordWindow() : void
      {
         PopUpMananger.centerWindow(this.createWindow(UIConfig.LEAVE_WORD_WINDOW),true);
      }
      
      public function showLiaoLiWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc1_:* = this._windowMap[UIConfig.LIAO_LI_MADE_WINDOW];
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.LIAO_LI_MADE_WINDOW,UIConfig.ITEM_WINDOW2_F);
      }
      
      public function get mendEtcWindow() : *
      {
         return this._windowMap[UIConfig.MEND_ETC_WINDOW];
      }
      
      public function get tiwenWindow2() : *
      {
         return this._windowMap[UIConfig.XIUXING_TIWEN_WINDOW2];
      }
      
      public function showMendEtcWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.MEND_ETC_WINDOW);
      }
      
      public function showYellowEquipLianZhiWindow(param1:int = 0, param2:ItemData = null) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc3_:YellowEquipLianZhiWindow = this._windowMap[UIConfig.YELLOWEQUIP_LIANZHI_WINDOW];
         if(_loc3_)
         {
            this.deleteTwoWindow(UIConfig.YELLOWEQUIP_LIANZHI_WINDOW,UIConfig.ITEM_WINDOW2_F);
         }
         else
         {
            if(this.itemFrame && Boolean(this.itemFrame.subWindow))
            {
               this.itemFrame.subWindow.onCloseBtnClick(null);
            }
            this.centerTwoWindow(UIConfig.YELLOWEQUIP_LIANZHI_WINDOW,UIConfig.ITEM_WINDOW2_F);
            _loc3_ = this._windowMap[UIConfig.YELLOWEQUIP_LIANZHI_WINDOW];
            _loc3_.init(param1,param2);
         }
      }
      
      public function onVip_updateStatus(param1:Object) : void
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:Date = null;
         var _loc6_:DisplayObject = null;
         var _loc7_:Object = null;
         var _loc2_:int = int(param1.itemId);
         this.buffPanel.removeBuff(_loc2_);
         if(param1.vipLevel > 0)
         {
            API.dataCenter.isVIP = true;
            _loc3_ = StringTool.getItemString(_loc2_);
            _loc4_ = StringTool.getItemString(_loc2_,"desc");
            _loc5_ = param1.vipExpireTime;
            _loc4_ += CN.replaceString(CN.VIP_BUFF_EXPIRATION,_loc5_.fullYear,_loc5_.month + 1,_loc5_.date,_loc5_.hours,_loc5_.minutes);
            _loc6_ = PicTool.getItemPic(_loc2_);
            _loc7_ = {
               "skillId":_loc2_,
               "name":_loc3_,
               "type":-1,
               "remainTime":int.MAX_VALUE,
               "totalTime":int.MAX_VALUE,
               "desc":_loc4_,
               "icon":_loc6_
            };
            this.buffPanel.autoRemove = false;
            this.buffPanel.addBuff(_loc7_);
         }
         else
         {
            API.dataCenter.isVIP = false;
         }
      }
      
      public function setItemInfoWindowData(param1:Object, param2:int = 0) : void
      {
         this.removeItemInfoWindow(null);
         if(!this.itemInfoWindow)
         {
            this.setDOShow(UIConfig.ITEM_INFO_WINDOW,true);
         }
         switch(param2)
         {
            case 0:
               this.itemInfoWindow.setValue(param1);
               break;
            case 1:
               this.itemInfoWindow.setYizhiItemTip(param1);
               break;
            case 2:
               this.itemInfoWindow.setURLTip(param1);
         }
      }
      
      public function get proposalWindow2() : *
      {
         return this._windowMap[UIConfig.PROPOSAL2_WINDOW];
      }
      
      private function __setWindowVisible(param1:MenuEvent) : void
      {
         var _loc2_:* = undefined;
         if(param1.windowName != UIConfig.FACE_WINDOW && param1.windowName != UIConfig.CHAR_WINDOW_F && param1.windowName != UIConfig.SKILL_FRAME && param1.windowName != UIConfig.PET_WINDOW)
         {
            if(KuaFuManager.getInstance().inKuaFuBattle())
            {
               return;
            }
         }
         switch(param1.windowName)
         {
            case UIConfig.FACE_WINDOW:
               this.reverseDisplay(UIConfig.FACE_WINDOW);
               if(this.faceWindow)
               {
                  this.faceWindow.x = mouseX;
                  this.faceWindow.y = mouseY - this.faceWindow.height;
               }
               _loc2_ = this.faceWindow;
               break;
            case UIConfig.CHAR_WINDOW_F:
               this.reverseDisplay(UIConfig.CHAR_WINDOW_F);
               _loc2_ = this.charWindow;
               break;
            case UIConfig.ITEM_FRAME:
               this.reverseDisplay(UIConfig.ITEM_WINDOW2_F);
               _loc2_ = this.itemFrame;
               break;
            case UIConfig.SKILL_FRAME:
               this.reverseDisplay(UIConfig.SKILL_WINDOW_F);
               _loc2_ = this.skillWindow;
               break;
            case UIConfig.SYSTEM_CONFIG_WINDOW:
               this.reverseDisplay(UIConfig.SYSTEM_CONFIG_WINDOW_F);
               _loc2_ = this.systemConfigWindow;
               break;
            case UIConfig.QUEST_WINDOW:
               this.reverseDisplay(UIConfig.MQUESTION_WINDOW);
               _loc2_ = this.questWindow;
               break;
            case UIConfig.TROOP_WINDOW:
               this.reverseDisplay(UIConfig.TROOP_WINDOW);
               _loc2_ = this.troopWindow;
               break;
            case UIConfig.FRIEND_WINDOW:
               if(FriendChatManage.getInstance().openMsg())
               {
                  return;
               }
               this.reverseDisplay(UIConfig.FRIEND_WINDOW);
               _loc2_ = this.friendWindow;
               break;
            case UIConfig.CASH_SHOP_WINDOW:
               this.setCashShopVisible();
               _loc2_ = this.cashShopWindow;
               break;
            case UIConfig.CHANGE_CHANNEL_FRAME:
               this.reverseDisplay(UIConfig.CHANNEL_LIST_WINDOW);
               _loc2_ = this.changeChannelFrame;
               break;
            case UIConfig.PET_WINDOW:
               this.reverseDisplay(UIConfig.PET_WINDOW);
               _loc2_ = this.petWindow;
               break;
            case UIConfig.FAMILY_WINDOW:
               _loc2_ = this.famillyManager.showMainWindow();
         }
         if(_loc2_)
         {
            if(contains(_loc2_))
            {
               DepthManager.bringToTop(_loc2_,getChildIndex(this.scrolledAnnouncePane));
            }
            else
            {
               API.resetFocus();
            }
         }
      }
      
      public function showCheckInWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
         if(this.prizeWindow && Boolean(this.prizeWindow.parent))
         {
            this.prizeWindow.changeCheckInTab();
         }
      }
      
      public function get showLingdangZhanchangTime() : *
      {
         return this._windowMap[UIConfig.SHOW_LINGDANG_ZHANCHANG_TIME];
      }
      
      public function closeRemitKuafu3v3Window() : void
      {
         if(this.remitKuafu3v3Window)
         {
            this.remitKuafu3v3Window.onCloseBtnClick(null);
         }
      }
      
      public function get agreestToturWindow() : *
      {
         return this._windowMap[UIConfig.AGREEST_TOTUR_WINDOW];
      }
      
      public function get yaoqingShuangxiuWindow() : *
      {
         return this._windowMap[UIConfig.YAO_QING_SHUANG_XIU_WINDOW_F];
      }
      
      public function setDOShow(param1:String, param2:Boolean) : void
      {
         var _loc4_:int = 0;
         var _loc3_:MWindow = this._windowMap[param1];
         if(param2)
         {
            _loc4_ = contains(this.scrolledAnnouncePane) ? getChildIndex(this.scrolledAnnouncePane) : numChildren - 1;
            if(Boolean(_loc3_) && contains(_loc3_))
            {
               _loc4_ = !(_loc3_ is ButtonsWindow) ? _loc4_ : getChildIndex(this.menuPane) + 1;
               DepthManager.bringToTop(_loc3_,_loc4_);
            }
            else
            {
               _loc3_ = this.createWindow(param1);
               if(_loc3_ is SmallMapWindow)
               {
                  this.smallMapWindow.x = Config.STAGE_WIDTH - this.smallMapWindow.width;
                  this.smallMapWindow.y = 0;
               }
               else if(_loc3_ is DetailsWindow)
               {
                  this.detailsWindow.positionWindow();
               }
               else if(_loc3_ is PrizeViewBar)
               {
                  this.prizeViewBar.x = Config.STAGE_WIDTH - this.prizeViewBar.width >> 1;
                  this.prizeViewBar.y = Config.STAGE_HEIGHT - 140;
               }
               else if(_loc3_ is ItemWindow2)
               {
                  API.client.requestCashMoney();
                  this.itemFrame.setData();
               }
               else if(_loc3_ is ButtonsWindow)
               {
                  _loc4_ = (this.prizeViewBar && contains(this.prizeViewBar) ? getChildIndex(this.prizeViewBar) : getChildIndex(this.menuPane)) + 1;
                  DepthManager.bringToTop(_loc3_,_loc4_);
               }
               if(_loc3_ is ZhanDouInfoWindow)
               {
                  _loc3_.x = Config.STAGE_WIDTH - _loc3_.width;
                  _loc3_.y = this.questTrackerWindow.y;
               }
               addChildAt(_loc3_,_loc4_);
            }
         }
         else
         {
            this.removeWindow(_loc3_);
         }
      }
      
      private function indexOfViewGift(param1:int) : Boolean
      {
         var _loc2_:Object = null;
         for each(_loc2_ in this.prizeFirstLoingData)
         {
            if(_loc2_.id == param1)
            {
               return true;
            }
         }
         return false;
      }
      
      private function onTransparentSprite2Click(param1:MouseEvent = null) : void
      {
         this.removeItemInfoWindow();
      }
      
      private function resizePos() : void
      {
         if(this.xianfaViewBar)
         {
            this.guoqinglibaoWindow.x = this.xianfaViewBar.x;
            this.guoqinglibaoWindow.y = this.xianfaViewBar.y - 20;
         }
         if(this.weishoulaixiWindow)
         {
            this.weishoulaixiWindow.y = this.guoqinglibaoWindow.y - 20;
         }
      }
      
      private function init(param1:Event = null) : void
      {
         SwitchController.initGameSwitch(Config.gameSwitch);
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.dragManager = DragManager.getInstance();
         this.charactorInfoPane = new CharactorInfoPaneF();
         this.detailsWindow = new DetailsWindowF();
         this.detailsWindow.positionWindow();
         this.buffPanel = new BuffPane();
         this.buffPanel.x = this.charactorInfoPane.width;
         this.chatPane = new ChatPaneF();
         this.chatPane.x = 1;
         this.chatPane.y = Config.STAGE_HEIGHT - 266;
         this.chatPane.addEventListener(MenuEvent.UI_SET_WINDOW_VISIBLE,this.__setWindowVisible,false,0,true);
         this.chatPane.addEventListener(ChatEvent.ONARROW_BTN,this.__setXiuxingViewBarY,false,0,true);
         this.leftBtn = new MLeft_ArrowBtn();
         this.leftBtn.x = 1;
         this.leftBtn.y = Config.STAGE_HEIGHT - 66;
         this.leftBtn.addEventListener(MouseEvent.CLICK,this.onClickLeftBtn);
         MToolTipText.createToolTip(PopUpMananger.stage,this.leftBtn,CN.CLICK_HIDE_CHATPANE);
         this.rightBtn = new MRight_ArrowBtn();
         this.rightBtn.x = 1;
         this.rightBtn.y = Config.STAGE_HEIGHT - 66;
         this.rightBtn.visible = false;
         this.rightBtn.addEventListener(MouseEvent.CLICK,this.onClickRightBtn);
         MToolTipText.createToolTip(PopUpMananger.stage,this.rightBtn,CN.CLICK_SHOW_CHATPANE);
         this.topActivityHideBtn = new MLeft_ArrowBtn();
         this.topActivityHideBtn.addEventListener(MouseEvent.CLICK,this.onClickTopActivityHideBtn);
         MToolTipText.createToolTip(PopUpMananger.stage,this.topActivityHideBtn,"点击隐藏活动栏");
         this.topActivityShowBtn = new MRight_ArrowBtn();
         this.topActivityShowBtn.visible = false;
         this.topActivityShowBtn.addEventListener(MouseEvent.CLICK,this.onClickTopActivityShowBtn);
         MToolTipText.createToolTip(PopUpMananger.stage,this.topActivityShowBtn,"点击展开活动栏");
         this.updateTopActivityTogglePosition();
         this.menuPane = new MenuPaneF();
         this.menuPane.x = Config.STAGE_WIDTH - this.menuPane.width >> 1;
         this.menuPane.y = Config.STAGE_HEIGHT - this.menuPane.height;
         this.menuPane.addEventListener(MenuEvent.UI_SET_WINDOW_VISIBLE,this.__setWindowVisible,false,0,true);
         this.smallMapWindow = new SmallMapWindowF();
         this.smallMapWindow.x = Config.STAGE_WIDTH - this.smallMapWindow.width;
         this.questTrackerWindow = new QuestTrackerWindow();
         this.questTrackerWindow.x = Config.STAGE_WIDTH - this.questTrackerWindow.width;
         this.questTrackerWindow.y = this.smallMapWindow.height + 5;
         this.questTrackerWindow.addEventListener(MenuEvent.UI_SET_WINDOW_VISIBLE,this.__setWindowVisible,false,0,true);
         this.bountyTrackerWindow = new BountyTrackerWindow();
         this.positionBountyTrackerWindow();
         this.questTrackerWindow.addEventListener(Event.RESIZE,this.positionBountyTrackerWindow,false,0,true);
         this.cuePane = new CuePane();
         this.cuePane.x = Config.STAGE_WIDTH - this.cuePane.width >> 1;
         this.cuePane.y = 100;
         addChild(this.cuePane);
         this._itemFrame = new ItemWindow2();
         this._itemFrame.setLocationCenter();
         this._itemFrame.windowName = UIConfig.ITEM_WINDOW2_F;
         this._windowMap[UIConfig.ITEM_WINDOW2_F] = this._itemFrame;
         UIMainEvent.dispatcher.addEventListener(UIMainEvent.UI_CREATE_TRANSPARENT_SPRITE,this.__createTransparentSprite,false,0,true);
         UIMainEvent.dispatcher.addEventListener(UIMainEvent.UI_REMOVE_TRANSPARENT_SPRITE,this.__removeTransparentSprite,false,0,true);
         UIMainEvent.dispatcher.addEventListener(UIMainEvent.UI_REMOVE_ITEM_INFO_WINDOW,this.removeItemInfoWindow,false,0,true);
         MenuEvent.dispatcher.addEventListener(MenuEvent.UI_SET_WINDOW_VISIBLE,this.__setWindowVisible,false,0,true);
         this.noticePnl = new NoticePnl();
         this.scrolledAnnouncePane = new ScrolledAnnouncePane();
         this.scrolledAnnouncePane.position();
         this.messageTipContainer = new Sprite();
         this.messageTipContainer.mouseEnabled = this.messageTipContainer.mouseChildren = false;
         MessageTipPane.container = this.messageTipContainer;
         this.messageTipContainer.x = Config.STAGE_WIDTH * 3 / 5;
         this.messageTipContainer.y = Config.STAGE_HEIGHT * 3 / 5;
         this.famillyManager = FamillyManager.getInstance();
         this.famillyManager.init(this);
         this.setDOShow(UIConfig.CHAR_WINDOW_F,true);
         if(this.charWindow)
         {
            this.setDOShow2(this.charWindow,false);
         }
         this.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
         if(this.prizeWindow)
         {
            this.setDOShow2(this.prizeWindow,false);
         }
         this.windows = [UIConfig.CHAR_WINDOW_F,UIConfig.CHAR_OTHER_WINDOW_F,UIConfig.ITEM_WINDOW2_F,UIConfig.SKILL_WINDOW_F,UIConfig.KEYBOARD_FRAME_F,UIConfig.SYSTEM_CONFIG_WINDOW_F,UIConfig.QUEST_WINDOW,UIConfig.TROOP_WINDOW,UIConfig.CASH_SHOP_WINDOW2_F,UIConfig.CHANNEL_LIST_WINDOW,UIConfig.FRIEND_WINDOW,UIConfig.REMIT_MAP_WINDOW_F,UIConfig.STALL_WINDOW,UIConfig.STALL_LIST_WINDOW,UIConfig.AUCTION_WINDOW,UIConfig.AUCTION_BID_WINDOW,UIConfig.PET_WINDOW,UIConfig.BI_GUAN_WINDOW_F,UIConfig.SUCCESS_WINDOW_F,UIConfig.TREASURE_BOX_WINDOW_F,UIConfig.XIN_FA_WINDOW_F,UIConfig.SHUANG_XIU_WINDOW_F,UIConfig.YAO_QING_SHUANG_XIU_WINDOW_F,UIConfig.STONE_WINDOW,UIConfig.STONE_CARRY_WINDOW,UIConfig.ENLARGE_WINDOW_F,UIConfig.GUA_JI_SETTING_WINDOW,UIConfig.WASH_POINT_WINDOW_F,UIConfig.PRIZE_WINDOW_F,UIConfig.PRIZE_VIEW_DETAIL_WINDOW,UIConfig.RANK_WINDOW_F,UIConfig.PET_INFO_WINDOW,UIConfig.EFFOR_DESIGNATION_WINDOW,UIConfig.DA_CHENG_EFFOR_WINDOW,UIConfig.COPY_WINDOW,UIConfig.REMIT_COPY_WINDOW_F,UIConfig.WANG_BOSS_WINDOW
         ,UIConfig.EQUIP_CONVERT_WINDOW,UIConfig.WORLD_BOSS_WINDOW,UIConfig.TOWER_WINDOW,UIConfig.BOUNTY_WINDOW,UIConfig.QUEST_ITEM_HAND_WINDOW,UIConfig.SELECT_INFO_WINDOW,UIConfig.ACTIVITY_WINDOW,UIConfig.DISTIL_ZQ_WINDOW,UIConfig.GU_WAN_SHOU_JI_WINDOW_F,UIConfig.WORLD_MAP_2,UIConfig.BEASTBADGE_CREATE_WINDOW,UIConfig.PKPane];
      }
      
      public function setEfforDesignationWindowVisible() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.EFFOR_DESIGNATION_WINDOW);
         if(this.efforDesignationWindow && Boolean(this.efforDesignationWindow.parent))
         {
            this.efforDesignationWindow.requestChengJiuSearch();
            this.efforDesignationWindow.requestChengJiuGainedList();
         }
      }
      
      public function get biGuanWindow() : *
      {
         return this._windowMap[UIConfig.BI_GUAN_WINDOW_F];
      }
      
      private function getSkillMessageTipPane2(param1:int, param2:int) : MessageTipPane2
      {
         var _loc3_:int = int(this.messageTipPane2s.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(this.messageTipPane2s[_loc4_].type == param1 && this.messageTipPane2s[_loc4_].data == param2)
            {
               return this.messageTipPane2s[_loc4_];
            }
            _loc4_++;
         }
         return null;
      }
      
      public function showYueliShenfuWindow(param1:Object, param2:Boolean = false) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(param2 || !this.yuelishenfuWindow)
         {
            this.reverseDisplay(UIConfig.YUELI_SHENFU_WINDOW);
         }
         if(this.yuelishenfuWindow)
         {
            this.yuelishenfuWindow.setData(param1);
         }
      }
      
      public function set isShowTipNoMPItems(param1:Boolean) : void
      {
         this._isShowTipNoMPItems = param1;
      }
      
      private function __closeUpLevelGuideTipPane(param1:GuideTipPaneEvent = null) : void
      {
         if(Boolean(this.upLevelGuideTipPane) && contains(this.upLevelGuideTipPane))
         {
            removeChild(this.upLevelGuideTipPane);
         }
         this.upLevelGuideTipPane = null;
      }
      
      public function closeChildWindow() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         while(_loc2_ < numChildren)
         {
            _loc1_ = getChildAt(_loc2_);
            if(_loc1_ is FamillyBossPrizeTip || _loc1_ is ShopWindow2 || _loc1_ is StorageWindow2 || _loc1_ is SuccessWindow || _loc1_ is TreasureBoxWindow || _loc1_ is ShowShenQiPvpTime || _loc1_ is HuSongQuestWindow || _loc1_ is ActivityTaskWindow || _loc1_ is JueDouWindow)
            {
               this.setDOShow(_loc1_.windowName,false);
            }
            _loc2_++;
         }
         JueDouManager.getInstance().removeJueDouBuff();
      }
      
      public function showWeishoulaixiWindow(param1:Array) : void
      {
         this.setDOShow(UIConfig.WEISHOU_LAIXI_WINDOW,false);
         if(param1.length == 0)
         {
            return;
         }
         this.setDOShow(UIConfig.WEISHOU_LAIXI_WINDOW,true);
         if(this.weishoulaixiWindow)
         {
            this.weishoulaixiWindow.setData(param1);
            this.weishoulaixiWindow.x = 6;
            this.weishoulaixiWindow.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - 3 * this._unitsHeight;
         }
         this.doLayoutLeftStringPane();
         this.applyTopActivityCollapsedState();
      }
      
      public function showXianfaWindow(param1:Object) : void
      {
         if(Config.Hide_XianFa)
         {
            return;
         }
         if(API.dataCenter.stats.level < XianfaViewBar.LIMIT_LEVEL)
         {
            return;
         }
         this.setDOShow(UIConfig.XIANFA_VIEW_BAR_WINDOW,true);
         if(this.xianfaViewBar)
         {
            this.xianfaViewBar.setData(param1);
            this.xianfaViewBar.x = 6;
            this.xianfaViewBar.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - 2 * this._unitsHeight;
         }
         this.doLayoutLeftStringPane();
         this.applyTopActivityCollapsedState();
      }
      
      public function get efforDesignationWindow() : *
      {
         return this._windowMap[UIConfig.EFFOR_DESIGNATION_WINDOW];
      }
      
      public function closeNPCWindow() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         if(CursorManager.getInstance().currentCursor)
         {
            CursorManager.getInstance().hideCurrentCursor(true);
            UIConfig.isDropItem = false;
            UIConfig.isSaleItem = false;
            UIConfig.isShangjiaItem = false;
            UIConfig.isSaveOrTakeItem = false;
         }
         QuestDialog.closeDialog();
         _loc2_ = 0;
         while(_loc2_ < numChildren)
         {
            _loc1_ = getChildAt(_loc2_);
            if(_loc1_ is WashPointWindow || _loc1_ is QuestItemHandWindow || _loc1_ is CopyWindow || _loc1_ is BailianWindow)
            {
               this.setDOShow(_loc1_.windowName,false);
            }
            _loc2_++;
         }
         this.setDOShow(UIConfig.GU_WAN_SHOU_JI_WINDOW_F,false);
         this.setDOShow(UIConfig.DAILY_QUEST_WINDOW,false);
         this.setDOShow(UIConfig.LIAO_LI_MADE_WINDOW,false);
         this.setDOShow(UIConfig.DUIHUAN_WINDOW,false);
         this.setDOShow(UIConfig.RENJU_KAIGUANG_WINDOW,false);
         this.setDOShow(UIConfig.RENJU_DUIHUAN_WINDOW,false);
         this.setDOShow(UIConfig.REFRESH_DAILY_QUEST_WINDOW,false);
         this.setDOShow(UIConfig.FAMILLY_QUEST_WINDOW,false);
         this.setDOShow(UIConfig.MARRY_CANJIA_WINDOW,false);
         if(this.shopWindow)
         {
            this.shopWindow.hideBuyCursor();
            this.shopWindow.hideSaleCursor();
         }
         if(this.storageWindow)
         {
            this.storageWindow.hideCursor();
         }
         if(this.myStallWindow)
         {
            this.myStallWindow.hideCursor();
         }
         if(UIConfig.isUseBossJuanzhou)
         {
            EquipManager.getInstance().hideLoading();
         }
      }
      
      public function get setPasswordPane3() : *
      {
         return this._windowMap[UIConfig.SETPASSWORD_PANE3];
      }
      
      public function get famillyPetFinishWindow() : *
      {
         return this._windowMap[UIConfig.FAMILLY_PETFINISH_WINDOW];
      }
      
      public function get divorceWindow() : *
      {
         return this._windowMap[UIConfig.DIVORCE_WINDOW];
      }
      
      public function get prizeViewDetailWindow() : *
      {
         return this._windowMap[UIConfig.PRIZE_VIEW_DETAIL_WINDOW];
      }
      
      public function showStoneWindowWithData(param1:ItemData) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(param1.nextId == 0)
         {
            API.ui.addNotice(CN.IS_STONE_LEVEL_MAX);
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.STONE_WINDOW,UIConfig.ITEM_WINDOW2_F);
         this.stoneWindow.showCompositeWindow(param1);
      }
      
      public function setStorageWindowVisible() : void
      {
         this.centerTwoWindow(UIConfig.STORAGE_WINDOW2,UIConfig.ITEM_WINDOW2_F);
      }
      
      public function showBeastBadgeCreateWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.beastBadgeCreateWindow)
         {
            this.deleteTwoWindow(UIConfig.BEASTBADGE_CREATE_WINDOW,UIConfig.ITEM_WINDOW2_F);
         }
         else
         {
            if(this.itemFrame && Boolean(this.itemFrame.subWindow))
            {
               this.itemFrame.subWindow.onCloseBtnClick(null);
            }
            this.centerTwoWindow(UIConfig.BEASTBADGE_CREATE_WINDOW,UIConfig.ITEM_WINDOW2_F);
            this.beastBadgeCreateWindow.init();
         }
      }
      
      public function showStallListWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.setDOShow(UIConfig.STALL_LIST_WINDOW,true);
         this.stallListWindow.init();
      }
      
      public function get yuelishenfuWindow() : *
      {
         return this._windowMap[UIConfig.YUELI_SHENFU_WINDOW];
      }
      
      public function get equipConvertWindow() : EquipConvertWindow
      {
         return this._windowMap[UIConfig.EQUIP_CONVERT_WINDOW] as EquipConvertWindow;
      }
      
      public function get xinfaWindow() : *
      {
         return this._windowMap[UIConfig.XIN_FA_WINDOW_F];
      }
      
      public function showDivorceWindow() : void
      {
         this.setDOShow(UIConfig.DIVORCE_WINDOW,true);
      }
      
      private function onPopupTipTime(param1:TimerEvent) : void
      {
         this.popupTipTime.removeEventListener(TimerEvent.TIMER,this.onPopupTipTime);
         this.popupTipTime.stop();
         this.popupTipTime = null;
         this.isComplete = true;
         if(this._popupTipData)
         {
            this.timeoutPopupTip();
         }
      }
      
      public function get rankWindow() : *
      {
         return this._windowMap[UIConfig.RANK_WINDOW_F];
      }
      
      public function get prizeBoxPropWindow() : *
      {
         return this._windowMap[UIConfig.PRIZEBOX_PROP_WINDOW];
      }
      
      private function removeTmpItemIcon(param1:MovieClip) : void
      {
         if(param1)
         {
            removeChild(param1);
            param1 = null;
         }
      }
      
      public function closeWindowOnEnterBattle() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         while(_loc2_ < numChildren)
         {
            _loc1_ = getChildAt(_loc2_);
            if(!(_loc1_ is CharactorInfoPane || _loc1_ is ChatPane || _loc1_ is SmallMapWindow || _loc1_ is QuestTrackerWindow || _loc1_ is BountyTrackerWindow || _loc1_ is MenuPane || _loc1_ is MessageTipPane || _loc1_ is MessageTipPane2 || _loc1_ is XianfaViewBar || _loc1_ is XiuxingViewBar || _loc1_ is NoticePnl || _loc1_ is NoticeMidWindow || _loc1_ is WeishoulaixiWindow || _loc1_ is PrizeViewBar || _loc1_ is CuePane || _loc1_ is PopupTipPane || _loc1_ is RefreshWindow || _loc1_ is LianZhanMC || _loc1_ is BuffPane))
            {
               if(!(_loc1_ == this.transparentSprite2 || _loc1_ == this.transparentSprite || _loc1_ == this.scrolledAnnouncePane || _loc1_ == this.messageTipContainer || _loc1_ == this.upLevelGuideTipPane || _loc1_ == this.mapNamePane || _loc1_ == this.leftBtn || _loc1_ == this.rightBtn || _loc1_ == this.topActivityHideBtn || _loc1_ == this.topActivityShowBtn || _loc1_ == this.playMoreTf))
               {
                  if(_loc1_ is MWindow)
                  {
                     this.setDOShow(_loc1_.windowName,false);
                  }
                  else
                  {
                     removeChild(_loc1_);
                  }
                  _loc2_--;
               }
            }
            _loc2_++;
         }
         var _loc3_:int = this.messageTipPane2s ? int(this.messageTipPane2s.length) : 0;
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            this.messageTipPane2s[_loc2_].visible = false;
            _loc2_++;
         }
         if(this.prizeViewBar)
         {
            this.prizeViewBar.visible = false;
         }
         if(this.xianfaViewBar)
         {
            this.xianfaViewBar.visible = false;
         }
         if(this.xiuxingViewBar)
         {
            this.xiuxingViewBar.visible = false;
         }
         if(this.weishoulaixiWindow)
         {
            this.weishoulaixiWindow.visible = false;
         }
         if(this.topActivityHideBtn)
         {
            this.topActivityHideBtn.visible = false;
         }
         if(this.topActivityShowBtn)
         {
            this.topActivityShowBtn.visible = false;
         }
         this.questTrackerWindow.onEnterBattle(true);
         this.smallMapWindow.onEnterBattle();
      }
      
      private function __createTransparentSprite(param1:UIMainEvent) : void
      {
         this.transparentSprite = new Sprite();
         var _loc2_:Shape = new Shape();
         _loc2_.graphics.beginFill(0,0);
         _loc2_.graphics.drawRect(0,0,Config.STAGE_WIDTH,Config.STAGE_HEIGHT);
         _loc2_.graphics.endFill();
         this.transparentSprite.addChild(_loc2_);
         var _loc3_:int = param1.uiComponent ? getChildIndex(param1.uiComponent) - 1 : getChildIndex(this.menuPane);
         addChildAt(this.transparentSprite,_loc3_);
      }
      
      public function on_muyevsxiao_warfieldStat(param1:int) : void
      {
         this.showLeftCountDownView(param1,ShowShenQiPvpTime.LINGDANG_ZHANCHAGN_TYPE);
      }
      
      public function onExiteBattle() : void
      {
         if(this.prizeViewBar)
         {
            this.prizeViewBar.visible = true;
         }
         if(this.xianfaViewBar)
         {
            this.xianfaViewBar.visible = !this._isTopActivityCollapsed;
         }
         if(this.xiuxingViewBar)
         {
            this.xiuxingViewBar.visible = !this._isTopActivityCollapsed;
         }
         if(this.weishoulaixiWindow)
         {
            this.weishoulaixiWindow.visible = true;
         }
         this.applyTopActivityCollapsedState();
         var _loc1_:int = this.messageTipPane2s ? int(this.messageTipPane2s.length) : 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.messageTipPane2s[_loc2_].visible = true;
            _loc2_++;
         }
         this.questTrackerWindow.onEnterBattle(false);
         this.smallMapWindow.onExitBattle();
      }
      
      public function get selectPlayerWindowInTroopWindow() : *
      {
         return this._windowMap[UIConfig.SELECT_PLAYER_2];
      }
      
      public function get selectPlayerWindowInShuangxiuWindow() : *
      {
         return this._windowMap[UIConfig.SELECT_PLAYER_WINDOW_IN_SHUANG_XIU_WINDOW_F];
      }
      
      public function setSuiShenPetWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.SUI_SHEN_PET);
         if(this.suiShenPet)
         {
            this.suiShenPet.x = this.tradeWindow.x - this.suiShenPet.width;
            this.suiShenPet.y = this.tradeWindow.y;
            this.suiShenPet.setData();
         }
      }
      
      public function get selectPlayerWindow() : *
      {
         return this._windowMap[UIConfig.SELECT_PLAYER_WINDOW_F];
      }
      
      public function get xiuxingViewBar() : *
      {
         return this._windowMap[UIConfig.XIUXING_VIEW_BAR_WINDOW];
      }
      
      public function get prizeViewBar() : *
      {
         return this._windowMap[UIConfig.PRIZE_VIEW_BAR];
      }
      
      public function escCloseWindow() : void
      {
         var _loc1_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:DisplayObject = null;
         var _loc6_:DisplayObject = null;
         if(CursorManager.getInstance().currentCursor)
         {
            CursorManager.getInstance().hideCurrentCursor(true);
            UIConfig.isDropItem = false;
            UIConfig.isSaleItem = false;
            UIConfig.isShangjiaItem = false;
            UIConfig.isSaveOrTakeItem = false;
            return;
         }
         this.removeTransparentSprite2();
         var _loc2_:int = PopUpMananger.stage.numChildren;
         _loc1_ = _loc2_;
         while(_loc1_ > 0)
         {
            _loc4_ = PopUpMananger.stage.getChildAt(_loc1_ - 1);
            if(_loc4_ is Sprite && _loc4_.numChildren > 0)
            {
               _loc5_ = _loc4_.getChildAt(_loc4_.numChildren - 1);
               if(_loc5_ is MWindow)
               {
                  if(_loc5_.isRespondESCKey)
                  {
                     _loc5_.onCloseBtnClick(null);
                  }
                  _loc5_ = null;
                  return;
               }
            }
            _loc1_--;
         }
         var _loc3_:int = numChildren;
         _loc1_ = _loc3_;
         while(_loc1_ > 0)
         {
            _loc6_ = getChildAt(_loc1_ - 1);
            if(_loc6_ is MWindow)
            {
               if(!(_loc6_ is SmallMapWindow || _loc6_ is QuestTrackerWindow || _loc6_ is BountyTrackerWindow || _loc6_ is TroopHPPane || _loc6_ is ButtonsWindow || _loc6_ is PrizeViewBar))
               {
                  if(_loc6_ is KeyboardFrame)
                  {
                     if(contains(_loc6_))
                     {
                        _loc6_.tryClose();
                     }
                     else
                     {
                        this.reverseDisplay(_loc6_.windowName);
                     }
                     return;
                  }
                  if(_loc6_.isRespondESCKey)
                  {
                     _loc6_.onCloseBtnClick(null);
                  }
                  _loc6_ = null;
                  API.resetFocus();
                  return;
               }
            }
            _loc1_--;
         }
         API.targetHandler.cancelTarget();
      }
      
      public function showEquipStrengthWindowWithData(param1:int, param2:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.setDOShow(UIConfig.EQUIP_STRENGTH_WINDOW,true);
         this.equipStrengthWindow.init(param1,param2);
      }
      
      public function removeItemInfoWindow(param1:UIMainEvent = null) : void
      {
         if(this.itemInfoWindow)
         {
            this.itemInfoWindow.onCloseBtnClick(null);
         }
      }
      
      public function get weishoulaixiWindow() : *
      {
         return this._windowMap[UIConfig.WEISHOU_LAIXI_WINDOW];
      }
      
      public function get windowMap() : Dictionary
      {
         return this._windowMap;
      }
      
      public function get selectGiftWindow() : *
      {
         return this._windowMap[UIConfig.SELECT_GIFT_WINDOW];
      }
      
      public function get stoneCarryWindow() : *
      {
         return this._windowMap[UIConfig.STONE_CARRY_WINDOW];
      }
      
      public function setTradeWindowVisible() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.TRADE_WINDOW_F,UIConfig.ITEM_WINDOW2_F);
         this.setSuiShenPetWindow();
      }
      
      public function showShopWindow(param1:Boolean = true) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.SHOP_WINDOW2_F,UIConfig.ITEM_WINDOW2_F);
      }
      
      public function showChoiceLibaoWindow() : void
      {
         this.setDOShow(UIConfig.CHOICE_LIBAO_WINDOW,true);
      }
      
      public function showOtherSkillWinow() : void
      {
         var _loc1_:Object = null;
         this.setDOShow(UIConfig.OTHER_SKILL_WINDOW,true);
         if(this.otherSkillWindow)
         {
            API.dataCenter.addCoupleSkillsToSkillInfoList(API.dataCenter.otherSkillInfoList,API.dataCenter.taLevel);
            _loc1_ = API.dataCenter.getDataForSkill(API.dataCenter.otherSkillInfoList,WeddingWindowController.getInstance().Data.job,API.dataCenter.taLevel);
            this.otherSkillWindow.setData(_loc1_);
         }
      }
      
      public function get kaiGuangWindow() : *
      {
         return this._windowMap[UIConfig.KAIGUANG_WINDOW];
      }
      
      private function onEnterFrameShowGetEquip(param1:Event) : void
      {
         var _loc2_:Object = null;
         if(this.getEquipTips.length > 0)
         {
            _loc2_ = this.getEquipTips.shift();
            if(_loc2_)
            {
               this.showGetEquipTip(_loc2_);
            }
         }
         else
         {
            removeEventListener(Event.ENTER_FRAME,this.onEnterFrameShowGetEquip);
         }
      }
      
      public function setTradeInviteBtnEnabled(param1:Boolean) : void
      {
         if(this.otherCharWindow)
         {
            this.otherCharWindow.setTradeInviteBtnEnabled(param1);
         }
      }
      
      public function showQuestDialogGuide(param1:int) : void
      {
         if(this.questDialog)
         {
            this.questDialog.showGuide(param1);
         }
      }
      
      public function removeEquipMessageTipPane2(param1:int, param2:int) : void
      {
         var _loc3_:MessageTipPane2 = null;
         var _loc4_:int = 0;
         for each(_loc3_ in this.messageTipPane2s)
         {
            if(_loc3_.type == param1 && _loc3_.data.position == param2 && contains(_loc3_))
            {
               _loc4_ = this.messageTipPane2s.indexOf(_loc3_);
               this.messageTipPane2s.splice(_loc4_,1);
               removeChild(_loc3_);
               _loc3_.removeData();
               _loc3_ = null;
            }
         }
      }
      
      private function doLayoutLeftStringPane() : void
      {
         var _loc1_:int = this.xianfaViewBar ? 3 : 2;
         if(this.weishoulaixiWindow)
         {
            this.weishoulaixiWindow.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - _loc1_ * this._unitsHeight;
         }
         if(this.guoqinglibaoWindow)
         {
            if(this.weishoulaixiWindow)
            {
               this.weishoulaixiWindow.y -= 20;
            }
         }
      }
      
      private function onClickTopActivityHideBtn(param1:MouseEvent) : void
      {
         this._isTopActivityCollapsed = true;
         this.applyTopActivityCollapsedState();
      }
      
      private function onClickTopActivityShowBtn(param1:MouseEvent) : void
      {
         this._isTopActivityCollapsed = false;
         this.applyTopActivityCollapsedState();
      }
      
      private function applyTopActivityCollapsedState() : void
      {
         var _loc1_:Boolean = !this._isTopActivityCollapsed;
         var _loc2_:Boolean = Boolean(this.getTopActivityCountDownPane()) || Boolean(this.xianfaViewBar) && Boolean(this.xianfaViewBar.parent) || Boolean(this.xiuxingViewBar) && Boolean(this.xiuxingViewBar.parent) || Boolean(this.weishoulaixiWindow) && Boolean(this.weishoulaixiWindow.parent);
         if(this.showShenqiPvpTime)
         {
            this.showShenqiPvpTime.visible = _loc1_;
         }
         if(this.showLingdangZhanchangTime)
         {
            this.showLingdangZhanchangTime.visible = _loc1_;
         }
         if(this.xianfaViewBar)
         {
            this.xianfaViewBar.visible = _loc1_;
         }
         if(this.xiuxingViewBar)
         {
            this.xiuxingViewBar.visible = _loc1_;
         }
         if(this.weishoulaixiWindow)
         {
            this.weishoulaixiWindow.visible = _loc1_;
         }
         if(this.topActivityHideBtn)
         {
            this.topActivityHideBtn.visible = _loc1_ && _loc2_;
         }
         if(this.topActivityShowBtn)
         {
            this.topActivityShowBtn.visible = !_loc1_ && _loc2_;
         }
         this.updateTopActivityTogglePosition();
      }
      
      private function updateTopActivityTogglePosition() : void
      {
         var _loc1_:DisplayObject = this.getTopActivityCountDownPane();
         var _loc2_:Number = 1;
         var _loc3_:Number = this.charactorInfoPane ? this.charactorInfoPane.y + this.charactorInfoPane.height - 2 : 52;
         var _loc4_:Rectangle = null;
         if(_loc1_)
         {
            _loc4_ = _loc1_.getBounds(this);
            _loc2_ = Math.max(1,_loc4_.left - 18);
            _loc3_ = Math.max(1,_loc4_.top - 20);
         }
         if(this.topActivityHideBtn)
         {
            this.topActivityHideBtn.x = _loc2_;
            this.topActivityHideBtn.y = _loc3_;
         }
         if(this.topActivityShowBtn)
         {
            this.topActivityShowBtn.x = _loc2_;
            this.topActivityShowBtn.y = _loc3_;
         }
         if(this.topActivityHideBtn && contains(this.topActivityHideBtn))
         {
            setChildIndex(this.topActivityHideBtn,numChildren - 1);
         }
         if(this.topActivityShowBtn && contains(this.topActivityShowBtn))
         {
            setChildIndex(this.topActivityShowBtn,numChildren - 1);
         }
      }
      
      private function getTopActivityCountDownPane() : DisplayObject
      {
         if(this.weishoulaixiWindow && this.weishoulaixiWindow.parent)
         {
            return this.weishoulaixiWindow as DisplayObject;
         }
         if(this.showLingdangZhanchangTime && this.showLingdangZhanchangTime.parent)
         {
            return this.showLingdangZhanchangTime as DisplayObject;
         }
         if(this.showShenqiPvpTime && this.showShenqiPvpTime.parent)
         {
            return this.showShenqiPvpTime as DisplayObject;
         }
         return null;
      }
      
      private function onClickCopyBtn(param1:MouseEvent) : void
      {
         CueManage.getInstance().addMsg(CueGird.TYPE_SHOUTU,{"students":[{
            "charId":API.dataCenter.stats.id,
            "channelId":1,
            "face":2,
            "job":2,
            "level":100,
            "name":"据kdj"
         }]});
      }
      
      public function showStoneWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.stoneWindow)
         {
            this.deleteTwoWindow(UIConfig.STONE_WINDOW,UIConfig.ITEM_WINDOW2_F);
         }
         else
         {
            this.showStoneWindowWithType(0);
         }
      }
      
      public function get questWindow() : *
      {
         return this._windowMap[UIConfig.MQUESTION_WINDOW];
      }
      
      public function get proposalWindow() : *
      {
         return this._windowMap[UIConfig.PROPOSAL_WINDOW];
      }
      
      public function createPopupTip(param1:Object) : void
      {
         this._popupTipData = param1;
         if(this.isComplete)
         {
            this.timeoutPopupTip();
         }
      }
      
      public function get unchainLookWindow() : *
      {
         return this._windowMap[UIConfig.UNCHAIN_LOOK_WINDOW];
      }
      
      public function reverseDisplay(param1:String) : void
      {
         var _loc3_:int = 0;
         var _loc2_:MWindow = this._windowMap[param1];
         if(Boolean(_loc2_) && contains(_loc2_))
         {
            this.removeWindow(_loc2_);
         }
         else
         {
            _loc2_ = this.createWindow(param1);
            if(_loc2_ is ItemWindow2)
            {
               API.client.requestCashMoney();
            }
            if(this.scrolledAnnouncePane.parent)
            {
               _loc3_ = getChildIndex(this.scrolledAnnouncePane);
            }
            else
            {
               _loc3_ = this.numChildren;
            }
            if(_loc2_ is WorldMap2 && this.remitMapWindow && Boolean(this.remitMapWindow.parent))
            {
               _loc3_ = getChildIndex(this.remitMapWindow);
            }
            if(_loc2_.x < 0 || _loc2_.x > Config.STAGE_WIDTH || _loc2_.y < 0 || _loc2_.y > Config.STAGE_HEIGHT)
            {
               _loc2_.x = Config.STAGE_WIDTH - _loc2_.width >> 1;
               _loc2_.y = Config.STAGE_HEIGHT - _loc2_.height >> 1;
            }
            if(_loc2_ is FamillyBossPrizeTip)
            {
               _loc2_.x = 0;
               _loc2_.y = 100;
            }
            if(_loc2_ is ZhanDouInfoWindow)
            {
               _loc2_.x = Config.STAGE_WIDTH - _loc2_.width;
               _loc2_.y = this.questTrackerWindow.y;
            }
            addChildAt(_loc2_,_loc3_);
         }
      }
      
      public function get equipUpgrageWindow() : *
      {
         return this._windowMap[UIConfig.JI_NENG_COMPOSITE_WINDOW];
      }
      
      public function showDachengEffor() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.setDOShow(UIConfig.DA_CHENG_EFFOR_WINDOW,true);
      }
      
      public function showMarryJuBanWindow() : void
      {
         this.reverseDisplay(UIConfig.MARRY_JUBAN_WINDOW);
      }
      
      public function get exchageShopWindow() : *
      {
         return this._windowMap[UIConfig.EXCHAGE_SHOP_WINDOW];
      }
      
      public function get remitCoypWindow() : *
      {
         return this._windowMap[UIConfig.REMIT_COPY_WINDOW_F];
      }
      
      public function get guoqinglibaoWindow() : *
      {
         return this._windowMap[UIConfig.GUOQING_LIBAO_WINDOW];
      }
      
      public function get reputeShopWindow() : *
      {
         return this._windowMap[UIConfig.REPUTE_SHOP_WINDOW];
      }
      
      public function setPrizeViewGetState(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         UIConfig.prizeViewGiftStateIndex = param1;
         if(!this.prizeFirstLoingData)
         {
            this.prizeFirstLoingData = [];
            _loc4_ = ImgUtil.getImg(ImgType.Gift,"firstlogin");
            _loc5_ = 0;
            while(_loc5_ < 10000)
            {
               if(!_loc4_.hasOwnProperty(_loc5_ + ""))
               {
                  break;
               }
               _loc6_ = {
                  "id":_loc5_,
                  "desc":_loc4_[_loc5_].desc,
                  "time":_loc4_[_loc5_].interval
               };
               this.prizeFirstLoingData.push(_loc6_);
               _loc5_++;
            }
         }
         if(this.indexOfViewGift(param1))
         {
            if(!this.prizeViewBar)
            {
               this.setDOShow(UIConfig.PRIZE_VIEW_BAR,true);
            }
            if(!this.prizeViewDetailWindow)
            {
               this.setDOShow(UIConfig.PRIZE_VIEW_DETAIL_WINDOW,true);
               if(this.prizeViewDetailWindow)
               {
                  this.setDOShow2(this.prizeViewDetailWindow,false);
               }
            }
            if(this.prizeViewBar)
            {
               this.prizeViewBar.setData(param1,param2,param3);
            }
            if(this.prizeViewDetailWindow)
            {
               this.prizeViewDetailWindow.setData(param1,param2,param3);
            }
         }
         else
         {
            this.setDOShow(UIConfig.PRIZE_VIEW_BAR,false);
            this.setDOShow(UIConfig.PRIZE_VIEW_DETAIL_WINDOW,false);
         }
      }
      
      public function get gouMaiWindow() : *
      {
         return this._windowMap[UIConfig.BUY_EQP_WINDOW_F];
      }
      
      public function showSelectInfoWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.SELECT_INFO_WINDOW);
      }
      
      private function removeWindow(param1:DisplayObject) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param1 is MWindow && !UIConfig.isShuangxiupane)
         {
            param1.onCloseBtnClick(null);
         }
         else if(contains(param1))
         {
            removeChild(param1);
         }
      }
      
      public function showMuYeZhanDouInfoWindow(param1:Boolean) : void
      {
         this.setDOShow(UIConfig.MUYE_BATTLE_ZHANDOU_WINDOW,param1);
      }
      
      public function checkGetEquipTip(param1:Object) : void
      {
         this.getEquipTips.push(param1);
         if(!hasEventListener(Event.ENTER_FRAME))
         {
            addEventListener(Event.ENTER_FRAME,this.onEnterFrameShowGetEquip);
         }
      }
      
      public function showXiuxingWindow(param1:Object) : void
      {
         if(API.dataCenter.stats.level < 30)
         {
            return;
         }
         this.setDOShow(UIConfig.XIUXING_VIEW_BAR_WINDOW,true);
         if(this.xiuxingViewBar)
         {
            this.xiuxingViewBar.setData(param1);
            this.xiuxingViewBar.x = 6;
            this.xiuxingViewBar.y = Config.STAGE_HEIGHT - 66 - this.chatPane._realityHeight - this._unitsHeight;
         }
         this.doLayoutLeftStringPane();
         this.applyTopActivityCollapsedState();
      }
      
      public function get lianzhanMC() : LianZhanMC
      {
         if(!this._lianzhanMC)
         {
            this._lianzhanMC = new LianZhanMC();
            this._lianzhanMC.setParent(this);
            this._lianzhanMC.setVisible(false);
            this._lianzhanMC.x = 200;
            this._lianzhanMC.y = 36;
         }
         return this._lianzhanMC;
      }
      
      public function get washPointWindow() : *
      {
         return this._windowMap[UIConfig.WASH_POINT_WINDOW_F];
      }
      
      public function destroyUIWindow(param1:String) : void
      {
         this._windowMap[param1] = null;
         delete this._windowMap[param1];
      }
      
      public function showHuSongNoticeWindow() : void
      {
         this.reverseDisplay(UIConfig.HUSONGNOTICE_WINDOW);
      }
      
      public function get skillWindow() : *
      {
         return this._windowMap[UIConfig.SKILL_WINDOW_F];
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         stage.stageFocusRect = false;
         PopUpMananger.stage = stage;
         PopUpMananger.uiMain = this;
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         stage.addEventListener(MouseEvent.MOUSE_UP,this._onUp,false,0,true);
      }
      
      private function onClickLeftBtn(param1:MouseEvent) : void
      {
         this.leftBtn.visible = false;
         this.rightBtn.visible = false;
         var _loc2_:Number = this.chatPane.x - this.chatPane.chatBg.width - 2;
         TweenLite.to(this.chatPane,0.5,{
            "x":_loc2_,
            "y":this.chatPane.y,
            "onComplete":this.showArrowRightBtn
         });
         Config.openDebugTrace = true;
      }
      
      public function showCopyFinishWindow(param1:int, param2:Array, param3:Array = null) : void
      {
         var _loc10_:Object = null;
         var _loc13_:* = null;
         var _loc15_:int = 0;
         this.setDOShow(UIConfig.COPY_FINISH_WINDOW_F,true);
         var _loc4_:Array = [];
         var _loc5_:Array = [];
         var _loc6_:String = param2[0] > 0 ? param2[0] + CN.COPY_FINISH_WINDOW_HOURS : "";
         var _loc7_:String = param2[1] > 0 ? param2[1] + CN.COPY_FINISH_WINDOW_MINUTE : "";
         var _loc8_:String = param2[2] > 0 ? param2[2] + CN.COPY_FINISH_WINDOW_SECOND : "";
         var _loc9_:Object = StringTool.getFuBenObj(param1);
         for each(_loc10_ in _loc9_.prize)
         {
            _loc4_.push(StringTool.getItemString(_loc10_.itemid));
            _loc5_.push(_loc10_.quantity);
         }
         if(Boolean(param3) && param3.length > 0)
         {
            _loc15_ = 0;
            while(_loc15_ < param3.length)
            {
               if(param3[_loc15_].itemid == -1)
               {
                  _loc4_.push(LangUtil.get("CHARACTOR_GOLD_COIN"));
               }
               else
               {
                  _loc4_.push(StringTool.getItemString(param3[_loc15_].itemid));
               }
               _loc5_.push(param3[_loc15_].count);
               _loc15_++;
            }
         }
         var _loc11_:String = "";
         var _loc12_:int = 0;
         while(_loc12_ < _loc4_.length)
         {
            if(_loc12_ == _loc4_.length - 1)
            {
               _loc11_ += "【" + _loc4_[_loc12_] + "×" + _loc5_[_loc12_] + "】";
            }
            else
            {
               _loc11_ += "【" + _loc4_[_loc12_] + "×" + _loc5_[_loc12_] + "】<br/>";
            }
            _loc12_++;
         }
         if(param2.length > 0)
         {
            _loc13_ = CN.replaceString(CN.COPY_FINISH_WINDOW_LUCKYBIRD_TIME,_loc6_,_loc7_,_loc8_);
         }
         else
         {
            _loc13_ = "<font color=\"#00ff00\">" + "" + "</font>";
         }
         var _loc14_:* = "<font color=\"#00ff00\">" + _loc11_ + "</font>";
         this.copyFinishWindow.setTextData(_loc13_,_loc14_,param1);
         this.copyFinishWindow.setLocationCenter(true,true);
      }
      
      public function deleteShuangxiuWindow() : void
      {
         this.deleteTwoWindow(UIConfig.SHUANG_XIU_WINDOW_F,UIConfig.SELECT_PLAYER_WINDOW_IN_SHUANG_XIU_WINDOW_F);
      }
      
      public function __onTransparentSpriteClick(param1:MouseEvent = null) : void
      {
         if(this.dragManager.dragSource == DragManager.EQUIP_WINDOW)
         {
            this.dragManager.removeDragDataProxy();
         }
         else if(this.dragManager.dragSource == DragManager.ITEM_WINDOW || this.dragManager.dragSource == DragManager.FORGE_WINDOW || this.dragManager.dragSource == DragManager.STORAGE_WINDOW && UIConfig.isEnableMove)
         {
            if(this.dragManager.dragSource == DragManager.STORAGE_WINDOW && UIConfig.isEnableMove)
            {
               UIConfig.isDestoryItem = false;
            }
            else
            {
               UIConfig.isDestoryItem = true;
            }
            if(!UIConfig.isSaleItem)
            {
               Mouse.show();
            }
            UIConfig.isEnableMove = false;
            this.itemFrame.destroyItem(this.dragManager.dragData);
            this.dragManager.removeDragDataProxy();
         }
         else
         {
            this.dragManager.removeDragDataProxy();
         }
      }
      
      public function showMuYeZhangChangWindow(param1:Boolean) : void
      {
         this.setDOShow(UIConfig.MUYE_BATTLE_ZHANCHANG_WINDOW,param1);
      }
      
      public function showEquipStrengthWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.reverseDisplay(UIConfig.EQUIP_STRENGTH_WINDOW);
         if(this.equipStrengthWindow)
         {
            this.equipStrengthWindow.init();
         }
      }
      
      public function get updatePasswordWindow() : *
      {
         return this._windowMap[UIConfig.UPDATEPASSWORD_WINDOW];
      }
      
      public function get itemInfoWindow() : *
      {
         return this._windowMap[UIConfig.ITEM_INFO_WINDOW];
      }
      
      private function _onUp(param1:MouseEvent) : void
      {
         var _loc2_:DisplayObject = DisplayObject(param1.target);
         if(this.dragManager.dragData != null && this.dragManager.dragDataProxy != null && _loc2_.parent is UIMain2)
         {
            this.__onTransparentSpriteClick(null);
         }
         else if(this.dragManager.dragData && !UIConfig.isEnableMove)
         {
            this.dragManager.removeDragDataProxy();
         }
         if(_loc2_.parent is UIMain2)
         {
            ProposalWindowController.getInstance().hideInputCursor();
            UpdateHunjieWindowController.getInstance().hideInputCursor();
         }
      }
      
      public function get treasureBoxWindow() : *
      {
         return this._windowMap[UIConfig.TREASURE_BOX_WINDOW_F];
      }
      
      private function removeTmpSkillIcon(param1:Object) : void
      {
         var _loc2_:Dictionary = new Dictionary();
         _loc2_[param1.tmpShortcutKeyId] = {
            "type":KeyDef.KEY_TYPE_SKILL,
            "action":param1.tmpSkillId
         };
         this.menuPane.dispatchDragEvent(_loc2_);
         if(this.tmpSkillIcons[param1.index])
         {
            removeChild(this.tmpSkillIcons[param1.index].tmpIcon);
         }
      }
      
      public function showGouYuCarryWindow(param1:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(SwitchController.onAndOffGouyucarryWindow())
         {
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.GOUYU_CARRY_WINDOW,UIConfig.ITEM_WINDOW2_F);
         this.gouYuCarryWindow.setData(param1);
      }
      
      public function showSkillDragAnimation(param1:MovieClip, param2:int) : void
      {
         var _loc4_:Object = null;
         var _loc5_:Point = null;
         var _loc3_:Array = this.menuPane.getEmptyCell();
         if(Boolean(_loc3_) && _loc3_.length == 2)
         {
            if(!this.tmpSkillIcons)
            {
               this.tmpSkillIcons = [];
            }
            param1.mouseChildren = param1.mouseEnabled = false;
            addChild(param1);
            _loc4_ = {
               "index":this.tmpSkillIcons.length,
               "tmpIcon":param1,
               "tmpSkillId":param2,
               "tmpShortcutKeyId":_loc3_[0]
            };
            this.tmpSkillIcons.push(_loc4_);
            _loc5_ = _loc3_[1];
            if(_loc3_)
            {
               TweenLite.to(param1,2,{
                  "x":_loc5_.x,
                  "y":_loc5_.y,
                  "onComplete":this.removeTmpSkillIcon,
                  "onCompleteParams":[_loc4_]
               });
            }
         }
      }
      
      public function get beastBadgeCreateWindow() : *
      {
         return this._windowMap[UIConfig.BEASTBADGE_CREATE_WINDOW];
      }
      
      public function get leaveWordWindow() : *
      {
         return this._windowMap[UIConfig.LEAVE_WORD_WINDOW];
      }
      
      public function get prizeCodeWidnow() : *
      {
         return this._windowMap[UIConfig.PRIZE_CODE_WIDNOW];
      }
      
      public function get muYeZhanDouWindow() : *
      {
         return this._windowMap[UIConfig.MUYE_BATTLE_ZHANDOU_WINDOW];
      }
      
      private function showArrowRightBtn() : void
      {
         this.rightBtn.visible = true;
      }
      
      public function removeSkillRightTips(param1:int, param2:int) : void
      {
         var _loc3_:MessageTipPane2 = null;
         var _loc4_:int = 0;
         for each(_loc3_ in this.messageTipPane2s)
         {
            if(_loc3_.type == param1 && _loc3_.data == param2 && contains(_loc3_))
            {
               _loc4_ = this.messageTipPane2s.indexOf(_loc3_);
               this.messageTipPane2s.splice(_loc4_,1);
               removeChild(_loc3_);
               _loc3_.removeData();
               _loc3_ = null;
            }
         }
      }
      
      public function showMengHuanPropRestWindow(param1:*) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.MENG_HUAN_PROP_RESET_WINDOW,UIConfig.ITEM_WINDOW2_F);
         var _loc2_:* = this._windowMap[UIConfig.MENG_HUAN_PROP_RESET_WINDOW];
         _loc2_.showPropPanle(param1);
      }
      
      public function get xianfaClewWindow() : *
      {
         return this._windowMap[UIConfig.XIANFA_OK_WINDOW];
      }
      
      public function get stallWindow() : *
      {
         return this._windowMap[UIConfig.OTHER_STALL_WINDOW];
      }
      
      public function showBeastBadgeCreateWindowWithData(param1:int, param2:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.BEASTBADGE_CREATE_WINDOW,UIConfig.ITEM_WINDOW2_F);
         this.beastBadgeCreateWindow.init(param1,param2);
      }
      
      public function showUnchainLookWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         PopUpMananger.removeWindow(this.unchainLookWindow);
         PopUpMananger.centerWindow(this.createWindow(UIConfig.UNCHAIN_LOOK_WINDOW),true);
      }
      
      public function get takePriaeWindow() : *
      {
         return this._windowMap[UIConfig.TAKE_PRIAE_WINDOW];
      }
      
      public function showProposalWindow(param1:Object) : void
      {
         this.setDOShow(UIConfig.PROPOSAL_WINDOW,true);
         if(this.proposalWindow)
         {
            this.proposalWindow.isProposa = false;
            this.proposalWindow.setData(param1);
         }
      }
      
      public function get equipStrengthWindow() : *
      {
         return this._windowMap[UIConfig.EQUIP_STRENGTH_WINDOW];
      }
      
      public function showOtherBaMenWindow(param1:Object) : void
      {
         API.ui.content.setDOShow(UIConfig.CHAR_OTHER_BAMEN_WINDOW,true);
         var _loc2_:CharOtherJinmaiWindow = API.ui.content.windowMap[UIConfig.CHAR_OTHER_BAMEN_WINDOW];
         _loc2_.setData(param1);
      }
      
      public function get showShenqiPvpTime() : *
      {
         return this._windowMap[UIConfig.SHOW_SHENQI_PVP_TIME];
      }
      
      private function __closeMessageTipPane2(param1:MessageTipPane2Event) : void
      {
         var _loc2_:MessageTipPane2 = param1.currentTarget as MessageTipPane2;
         var _loc3_:int = this.messageTipPane2s.indexOf(_loc2_);
         this.messageTipPane2s.splice(_loc3_,1);
         removeChild(_loc2_);
         _loc2_.removeData();
         _loc2_ = null;
      }
      
      public function showUpdateHunjieWindowAndItemWindow() : void
      {
         this.centerTwoWindow(UIConfig.UPDATE_HUNJIE_WINDOW,UIConfig.ITEM_WINDOW2_F);
      }
      
      public function initInGame() : void
      {
         if(this._gameInited)
         {
            return;
         }
         YiZhiManager.getInstance();
         this._gameInited = true;
         addChild(this.noticePnl);
         addChild(this.buffPanel);
         addChild(this.charactorInfoPane);
         addChild(this.chatPane);
         addChild(this.rightBtn);
         addChild(this.leftBtn);
         addChild(this.topActivityShowBtn);
         addChild(this.topActivityHideBtn);
         addChild(this.menuPane);
         this.addQuestTrackerWindow();
         this.questTrackerWindow.setQuests(QuestDataManager.getInstance().startQuestions,QuestDataManager.TAB_ACCEPTED);
         this.questTrackerWindow.setQuests(QuestDataManager.getInstance().waitQuestions,QuestDataManager.TAB_NOT_ACCEPTED);
         API.client.requestStartedQuestInfo();
         addChild(this.scrolledAnnouncePane);
         addChild(NoticeMidWindow.getInstance());
         addChild(NoticeMidWindow.getInstanceCopyRed());
         addChild(NoticeMidWindow.getInstanceCopyYellow());
         addChild(this.messageTipContainer);
         this.resize();
         this.popupTipTime = new Timer(60000,1);
         this.popupTipTime.addEventListener(TimerEvent.TIMER,this.onPopupTipTime,false,0,true);
         this.popupTipTime.start();
         API.ui.content.smallMapWindow.onLevelChanged();
         this.questBtn = BaseUtil.getButton("start");
         this.questBtn.x = 0;
         this.questBtn.y = this.charactorInfoPane.y + this.charactorInfoPane.height;
         addChild(this.questBtn);
         this.questBtn.addEventListener(MouseEvent.CLICK,this.clickHandler);
         this.clearBtn = BaseUtil.getButton("clear");
         this.clearBtn.x = this.questBtn.x + this.questBtn.width + 1;
         this.clearBtn.y = this.questBtn.y;
         addChild(this.clearBtn);
         this.clearBtn.addEventListener(MouseEvent.CLICK,this.clearHandler);
         this.copyBtn = BaseUtil.getButton("copy");
         this.copyBtn.x = this.questBtn.x;
         this.copyBtn.y = this.questBtn.y + this.questBtn.height;
         addChild(this.copyBtn);
         this.copyBtn.addEventListener(MouseEvent.CLICK,this.copyHandler);
         this.questLog = new TextField();
         this.questLog.width = 300;
         this.questLog.height = 400;
         this.questLog.wordWrap = this.questLog.multiline = true;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = 16773120;
         _loc1_.size = 12;
         this.questLog.defaultTextFormat = _loc1_;
         this.questLog.filters = BaseUtil.getGlowFilter();
         this.questLog.x = this.clearBtn.x + this.clearBtn.width + 1;
         this.questLog.y = this.questBtn.y;
         addChild(this.questLog);
         this.questLog.selectable = this.questLog.mouseEnabled = false;
         this.copyBtn.visible = this.clearBtn.visible = this.questLog.visible = this.questBtn.visible = WaiGuaHandler.getInstance().isDebug;
      }
      
      public function showKaiGuangWindow(param1:Object) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.KAIGUANG_WINDOW,UIConfig.ITEM_WINDOW2_F);
         if(this.kaiGuangWindow)
         {
            this.kaiGuangWindow.setData(param1);
         }
      }
      
      public function showFamillyBossTip(param1:int) : void
      {
         this.reverseDisplay(UIConfig.FAMILLY_BOSSPRIZETIP_WINDOW);
         this.famillyBossPrizeTip.passTimer(param1);
      }
      
      public function get successWindow() : *
      {
         return this._windowMap[UIConfig.SUCCESS_WINDOW_F];
      }
      
      public function get dachengEffor() : *
      {
         return this._windowMap[UIConfig.DA_CHENG_EFFOR_WINDOW];
      }
      
      public function showFamillyQuestWindow() : void
      {
         this.reverseDisplay(UIConfig.FAMILLY_QUEST_WINDOW);
      }
      
      public function get oldPlayerActivityWindow() : *
      {
         return this._windowMap[UIConfig.OLDPLAYER_ACTIVITY_WINDOW];
      }
      
      public function showCanJuanHeChengWindowWithData(param1:ItemData) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.itemFrame && Boolean(this.itemFrame.subWindow))
         {
            this.itemFrame.subWindow.onCloseBtnClick(null);
         }
         this.centerTwoWindow(UIConfig.JI_NENG_COMPOSITE_WINDOW,UIConfig.ITEM_WINDOW2_F);
         this.equipUpgrageWindow.validateItem(param1);
      }
      
      public function removeMessageTipPane2(param1:int) : void
      {
         var _loc3_:MessageTipPane2 = null;
         var _loc4_:int = 0;
         var _loc2_:int = MessageTipPane2.INSTANCE_TYPES.indexOf(param1);
         if(_loc2_ != -1)
         {
            for each(_loc3_ in this.messageTipPane2s)
            {
               if(_loc3_ && _loc3_.type == param1 && contains(_loc3_))
               {
                  _loc4_ = this.messageTipPane2s.indexOf(_loc3_);
                  this.messageTipPane2s.splice(_loc4_,1);
                  removeChild(_loc3_);
                  _loc3_.removeData();
                  _loc3_ = null;
               }
            }
         }
      }
      
      public function get keyboardFrame() : *
      {
         return this._windowMap[UIConfig.KEYBOARD_FRAME_F];
      }
      
      public function get systemConfigWindow() : *
      {
         return this._windowMap[UIConfig.SYSTEM_CONFIG_WINDOW_F];
      }
      
      public function get activityWindow() : *
      {
         return this._windowMap[UIConfig.ACTIVITY_WINDOW];
      }
      
      public function showMarryZengHuaWindow() : void
      {
         this.reverseDisplay(UIConfig.MARRY_ZENGHUA_WINDOW);
      }
      
      public function showTipNoHPItems() : void
      {
         if(this._isShowTipNoHPItems)
         {
            this.showMessageTipPane2(MessageTipPane2.TYPE_HP_PILL_SHORTAGE);
            this.isShowTipNoHPItems = false;
            API.waiGuaHandler.autoBuyLaMian();
         }
      }
      
      public function showRemitKuafu3v3Window() : void
      {
         this.setDOShow(UIConfig.REMIT_3V3_WINDOW_F,true);
         if(this.remitKuafu3v3Window)
         {
            this.remitKuafu3v3Window.init(1);
         }
      }
      
      public function showEliteCopyWindow(param1:int, param2:Array) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         this.reverseDisplay(UIConfig.ELITE_COPY_WINDOW_F);
         if(this.eliteCopyWindow)
         {
            this.eliteCopyWindow.setData(param1,param2);
         }
      }
      
      public function get stallListWindow() : *
      {
         return this._windowMap[UIConfig.STALL_LIST_WINDOW];
      }
      
      public function get petWindow() : *
      {
         return this._windowMap[UIConfig.PET_WINDOW];
      }
      
      public function showLingquPane() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.centerTwoWindow(UIConfig.BI_GUAN_WINDOW_F,UIConfig.LINGQU_BIGUAN_SHOUYI);
      }
   }
}

