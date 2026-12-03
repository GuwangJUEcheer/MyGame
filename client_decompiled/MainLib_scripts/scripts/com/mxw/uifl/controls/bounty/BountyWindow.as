package com.mxw.uifl.controls.bounty
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.tools.JobTool;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.net.URLRequest;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   
   public class BountyWindow extends MWindow
   {
      
      private static const ACCENT:uint = 12851770;
      
      private static const GOLD:uint = 16767724;
      
      private static const MUTED:uint = 12303291;
      
      private static const TEXT:uint = 15527148;
      
      private static const STATUS_OK:uint = 6732650;
      
      private static const ROW_H:Number = 72;
      
      private static const MINE_ROW_H:Number = 68;
      
      private static const DURATIONS:Array = [{
         "value":6,
         "label":"6h"
      },{
         "value":12,
         "label":"12h"
      },{
         "value":24,
         "label":"24h"
      },{
         "value":48,
         "label":"48h"
      }];
      
      private static const PAGE_SIZE:int = 5;
      
      private static const MINE_PAGE_SIZE:int = 3;
      
      private static const TAB_NAMES:Array = ["悬赏榜单","发布悬赏","我的"];
      
      private static const BG_IMAGE_URL:String = "images/BountyBg.jpg";
      
      private static const CONTENT_W:Number = 908;
      
      private static const CONTENT_H:Number = 545;
      
      private static const CONTENT_X:Number = 6;
      
      private static const CONTENT_Y:Number = 39;
      
      private static const WIN_W:Number = 920;
      
      private static const WIN_H:Number = 590;
      
      private static const SEARCH_ROW_H:Number = 48;
      
      private static const SEARCH_VIEW_H:Number = 230;
      
      private var _tabBar:TabButtonBar;
      
      private var _contentYellow:Sprite;
      
      private var _contentBgImage:DisplayObject;
      
      private var _bgLoader:Loader;
      
      private var _bgDim:Shape;
      
      private var _panels:Array;
      
      private var _selectedTab:int = 0;
      
      private var _ignoreTabSelect:Boolean = false;
      
      private var _statusTf:TextField;
      
      private var _listCountTf:TextField;
      
      private var _listKeywordInput:MTextInput2;
      
      private var _listContent:Sprite;
      
      private var _listEmptyTf:TextField;
      
      private var _listPageTf:TextField;
      
      private var _listPage:int = 0;
      
      private var _listTotal:int = 0;
      
      private var _listFilter:int = 0;
      
      private var _listItems:Array;
      
      private var _listLoaded:Boolean = false;
      
      private var _listPrevBtn:MButton3;
      
      private var _listNextBtn:MButton3;
      
      private var _selectedBounty:Object;
      
      private var _detailContent:Sprite;
      
      private var _detailRewardHolder:Sprite;
      
      private var _acceptBtn:MButton3;
      
      private var _claimBtn:MButton3;
      
      private var _listRowDataMap:Dictionary = new Dictionary(true);
      
      private var _mineRowDataMap:Dictionary = new Dictionary(true);
      
      private var _rowVisualMap:Dictionary = new Dictionary(true);
      
      private var _selectedListRow:Sprite;
      
      private var _selectedMineRow:Sprite;
      
      private var _selectedTarget:Object;
      
      private var _targetInfoTf:TextField;
      
      private var _searchNameInput:MTextInput2;
      
      private var _searchResultPane:ScrollPane;
      
      private var _searchResult:Sprite;
      
      private var _searchResults:Array;
      
      private var _searchTimes:Array;
      
      private var _searchPickMap:Dictionary = new Dictionary(true);
      
      private var _goldInput:MTextInput2;
      
      private var _ybInput:MTextInput2;
      
      private var _killsInput:MTextInput2;
      
      private var _messageInput:MTextInput2;
      
      private var _durationBtns:Array;
      
      private var _durationHours:int = 24;
      
      private var _rewardCells:Array;
      
      private var _rewardSlots:Array;
      
      private var _publishBtn:MButton3;
      
      private var _publishHintTf:TextField;
      
      private var _anonymousCheck:MCheckBox;
      
      private var _minePublishContent:Sprite;
      
      private var _mineAcceptContent:Sprite;
      
      private var _minePublish:Array;
      
      private var _mineAccept:Array;
      
      private var _minePublishPage:int = 0;
      
      private var _mineAcceptPage:int = 0;
      
      private var _minePublishPrevBtn:MButton3;
      
      private var _minePublishNextBtn:MButton3;
      
      private var _minePublishPageTf:TextField;
      
      private var _mineAcceptPrevBtn:MButton3;
      
      private var _mineAcceptNextBtn:MButton3;
      
      private var _mineAcceptPageTf:TextField;
      
      private var _mineDetailContent:Sprite;
      
      private var _mineRewardHolder:Sprite;
      
      private var _mineSelected:Object;
      
      private var _mineIsPublish:Boolean = true;
      
      private var _mineCancelBtn:MButton3;
      
      private var _mineAbortBtn:MButton3;
      
      private var _mineClaimBtn:MButton3;
      
      public function BountyWindow()
      {
         super();
         this._panels = [];
         this._listItems = [];
         this._searchResults = [];
         this._searchTimes = [];
         this._rewardCells = [];
         this._rewardSlots = [];
         this._durationBtns = [];
         this._minePublish = [];
         this._mineAccept = [];
         this.createUI();
         title = "地下换金所";
         addEventListener(Event.ADDED_TO_STAGE,this.onAdded,false,0,true);
      }
      
      private function onAdded(param1:Event) : void
      {
         this.refreshCurrentTab();
      }
      
      private function onRulesClick(param1:MouseEvent) : void
      {
         var text:String = "<p align=\'center\'><font size=\'19\' color=\'#FFD76A\'><b>地下换金所玩法说明</b></font></p>" + "<textformat leading=\'5\'><p align=\'left\'>" + "<font size=\'17\' color=\'#FFD76A\'><b>【一、基本玩法】</b></font><br>" + "<font size=\'15\' color=\'#FFFFFF\'>" + "1. 发布者选择悬赏目标、击杀次数、<br>" + "　 悬赏时限，并提供金币、元宝或道具奖励。<br>" + "2. 接取者需在时限内击杀目标指定次数。<br>" + "3. 完成任务后，接取者获得悬赏奖励。</font><br><br>" + "<font size=\'17\' color=\'#FFD76A\'><b>【二、发布规则】</b></font><br>" + "<font size=\'15\' color=\'#FFFFFF\'>" + "1. 发布悬赏需缴纳 <font color=\'#FFD76A\'><b>500元宝</b></font>保证金。<br>" + "2. 同一角色最多同时发布 <font color=\'#FFD76A\'><b>3个</b></font>悬赏。<br>" + "3. 发布者主动取消：已缴保证金扣除、不退还。<br>" + "4. 超时无人接取：发布保证金不退。<br>" + "5. 接取者完成任务，或接取后超时未完成：<br>" + "　 发布保证金退还。</font><br><br>" + "<font size=\'17\' color=\'#FFD76A\'><b>【三、接取规则】</b></font><br>" + "<font size=\'15\' color=\'#FFFFFF\'>" + "1. 接取悬赏需缴纳 <font color=\'#FFD76A\'><b>500元宝</b></font>保证金。<br>" + "2. 同一角色最多同时接取 <font color=\'#FFD76A\'><b>3个</b></font>悬赏。<br>" + "3. 与发布者或悬赏目标同家族时不可接取。<br>" + "4. 退出、被移出或家族解散后 <font color=\'#FFD76A\'><b>3天</b></font>内不可接取；<br>" + "　 期间加入新家族也不会解除限制。<br>" + "5. 完成任务：接取保证金退还。<br>" + "6. 放弃或超时未完成：接取保证金不退。<br>" + "7. 发布与接取保证金均由游戏方收取。</font><br><br>" + "<font size=\'17\' color=\'#FFD76A\'><b>【四、奖励手续费】</b></font><br>" + "<font size=\'15\' color=\'#FFFFFF\'>" + "1. 完成奖励扣除 <font color=\'#FFD76A\'><b>10%</b></font>作为黑市运营费。<br>" + "2. 金币、元宝：按10%四舍五入扣除。<br>" + "3. 道具：每10个扣1个并四舍五入。<br>" + "　 5～14个扣1个，15～24个扣2个。</font>" + "</p></textformat>";
         MDialog.showMessageDialog(text,stage,null,true,MDialog.OK,16777215,false,520);
      }
      
      private function createUI() : void
      {
         background = new MWindow_background();
         background.width = WIN_W;
         background.height = WIN_H;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this._contentYellow = new MYellow_background();
         this._contentYellow.width = CONTENT_W;
         this._contentYellow.height = CONTENT_H;
         this._contentYellow.x = CONTENT_X;
         this._contentYellow.y = CONTENT_Y;
         addChild(this._contentYellow);
         this._bgDim = new Shape();
         this._bgDim.graphics.beginFill(658968,0.42);
         this._bgDim.graphics.drawRect(0,0,CONTENT_W,CONTENT_H);
         this._bgDim.graphics.endFill();
         this._bgDim.x = CONTENT_X;
         this._bgDim.y = CONTENT_Y;
         this._bgDim.visible = false;
         addChild(this._bgDim);
         this.loadContentBackground(BG_IMAGE_URL);
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 20;
         this._tabBar.y = 38;
         this._tabBar.buttonSize = [110,110,90];
         this._tabBar.horizontalGap = 2;
         this._tabBar.dataProvider = TAB_NAMES;
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.onTabBarSelect,false,0,true);
         var tabLine:Shape = new Shape();
         tabLine.graphics.lineStyle(1,ACCENT,0.55);
         tabLine.graphics.moveTo(16,58);
         tabLine.graphics.lineTo(904,58);
         addChild(tabLine);
         addChild(this._tabBar);
         this._statusTf = this.tf("",11,MUTED,false,360,42,420,"right");
         addChild(this._statusTf);
         var rulesBtn:MButton3 = BaseUtil.getButton("悬赏说明");
         rulesBtn.width = 96;
         rulesBtn.x = 796;
         rulesBtn.y = 34;
         rulesBtn.addEventListener(MouseEvent.CLICK,this.onRulesClick,false,0,true);
         addChild(rulesBtn);
         this.createListPanel();
         this.createPublishPanel();
         this.createMinePanel();
         this._ignoreTabSelect = true;
         this._tabBar.selectedIndex = 0;
         this._ignoreTabSelect = false;
         this.selectTabQuiet(0);
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
         titleTextField.y = 2;
      }
      
      private function loadContentBackground(relativePath:String) : void
      {
         if(!relativePath || relativePath.length == 0)
         {
            return;
         }
         try
         {
            if(this._bgLoader)
            {
               try
               {
                  this._bgLoader.close();
               }
               catch(e1:*)
               {
               }
               this._bgLoader = null;
            }
            this._bgLoader = new Loader();
            this._bgLoader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onBgLoaded,false,0,true);
            this._bgLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onBgLoadError,false,0,true);
            this._bgLoader.load(new URLRequest(Config.BASE_URL + relativePath));
         }
         catch(e2:*)
         {
         }
      }
      
      private function onBgLoaded(e:Event) : void
      {
         var insertAt:int;
         var loader:Loader = null;
         var content:DisplayObject = null;
         try
         {
            loader = e.currentTarget.loader as Loader;
            if(!loader || !loader.content)
            {
               return;
            }
            content = loader.content;
            content.x = CONTENT_X;
            content.y = CONTENT_Y;
            content.width = CONTENT_W;
            content.height = CONTENT_H;
            if(this._contentBgImage && this._contentBgImage.parent)
            {
               this._contentBgImage.parent.removeChild(this._contentBgImage);
            }
            this._contentBgImage = content;
            insertAt = this.getChildIndex(this._contentYellow) + 1;
            this.addChildAt(this._contentBgImage,insertAt);
            if(this._contentYellow)
            {
               this._contentYellow.visible = false;
            }
            if(this._bgDim)
            {
               this._bgDim.visible = true;
               if(this._bgDim.parent)
               {
                  this.setChildIndex(this._bgDim,this.getChildIndex(this._contentBgImage) + 1);
               }
            }
         }
         catch(err:*)
         {
         }
      }
      
      private function onBgLoadError(e:IOErrorEvent) : void
      {
         if(this._contentYellow)
         {
            this._contentYellow.visible = true;
         }
         if(this._bgDim)
         {
            this._bgDim.visible = false;
         }
      }
      
      private function createListPanel() : void
      {
         var panel:Sprite = new Sprite();
         var pageBarX:Number = 0;
         panel.x = 16;
         panel.y = 60;
         addChild(panel);
         this._panels.push(panel);
         panel.addChild(this.card(0,0,560,518,1315860,0.92,4473924,0.55));
         panel.addChild(this.card(570,0,318,518,1315860,0.92,ACCENT,0.4));
         panel.addChild(this.tf("悬赏列表",14,GOLD,true,16,10,100));
         this._listCountTf = this.tf("",12,TEXT,false,110,12,200);
         panel.addChild(this._listCountTf);
         this._listKeywordInput = this.makeStyledInput(16,36,200,24,16);
         panel.addChild(this._listKeywordInput);
         var searchBtn:MButton3 = BaseUtil.getButton("搜索");
         searchBtn.width = 70;
         searchBtn.x = 226;
         searchBtn.y = 34;
         searchBtn.addEventListener(MouseEvent.CLICK,this.onListSearch,false,0,true);
         panel.addChild(searchBtn);
         var refreshBtn:MButton3 = BaseUtil.getButton("刷新");
         refreshBtn.width = 70;
         refreshBtn.x = 304;
         refreshBtn.y = 34;
         refreshBtn.addEventListener(MouseEvent.CLICK,this.onListRefresh,false,0,true);
         panel.addChild(refreshBtn);
         this._listContent = new Sprite();
         this._listContent.x = 10;
         this._listContent.y = 68;
         panel.addChild(this._listContent);
         this._listEmptyTf = this.tf("暂无悬赏，去「发布悬赏」页发布一条吧",13,MUTED,false,40,200,480,"center");
         panel.addChild(this._listEmptyTf);
         pageBarX = (560 - 70 - 8 - 120 - 8 - 70) / 2;
         this._listPrevBtn = BaseUtil.getButton("上一页");
         this._listPrevBtn.width = 70;
         this._listPrevBtn.x = pageBarX;
         this._listPrevBtn.y = 478;
         this._listPrevBtn.addEventListener(MouseEvent.CLICK,this.onListPrev,false,0,true);
         panel.addChild(this._listPrevBtn);
         this._listPageTf = this.tf("第1页 / 共1页",12,TEXT,false,pageBarX + 78,482,120,"center");
         panel.addChild(this._listPageTf);
         this._listNextBtn = BaseUtil.getButton("下一页");
         this._listNextBtn.width = 70;
         this._listNextBtn.x = pageBarX + 78 + 120 + 8;
         this._listNextBtn.y = 478;
         this._listNextBtn.addEventListener(MouseEvent.CLICK,this.onListNext,false,0,true);
         panel.addChild(this._listNextBtn);
         panel.addChild(this.tf("悬赏详情",14,GOLD,true,586,10,280));
         this._detailContent = new Sprite();
         this._detailContent.x = 582;
         this._detailContent.y = 38;
         panel.addChild(this._detailContent);
         this.clearDetailPane(this._detailContent,"请选择左侧一条悬赏查看详情");
         var rewardSep:Shape = new Shape();
         rewardSep.graphics.lineStyle(1,ACCENT,0.45);
         rewardSep.graphics.moveTo(582,326);
         rewardSep.graphics.lineTo(880,326);
         panel.addChild(rewardSep);
         panel.addChild(this.tf("奖励道具",12,GOLD,true,586,334,200));
         this._detailRewardHolder = new Sprite();
         this._detailRewardHolder.x = 586;
         this._detailRewardHolder.y = 358;
         panel.addChild(this._detailRewardHolder);
         this._acceptBtn = BaseUtil.getButton("接取悬赏");
         this._acceptBtn.width = 130;
         this._acceptBtn.x = 590;
         this._acceptBtn.y = 470;
         this._acceptBtn.addEventListener(MouseEvent.CLICK,this.onAcceptClick,false,0,true);
         panel.addChild(this._acceptBtn);
         this._claimBtn = BaseUtil.getButton("领取奖励");
         this._claimBtn.width = 130;
         this._claimBtn.x = 740;
         this._claimBtn.y = 470;
         this._claimBtn.addEventListener(MouseEvent.CLICK,this.onClaimClick,false,0,true);
         panel.addChild(this._claimBtn);
      }
      
      private function createPublishPanel() : void
      {
         var panel:Sprite = new Sprite();
         var i:int = 0;
         var cell:SimpleItemCell = null;
         var dBtn:MButton3 = null;
         var sBtn:MButton3 = null;
         var duration:Object = null;
         panel.x = 16;
         panel.y = 60;
         addChild(panel);
         this._panels.push(panel);
         panel.addChild(this.card(0,0,888,518,1315860,0.92,ACCENT,0.35));
         panel.addChild(this.tf("① 搜索目标角色",14,GOLD,true,16,10,300));
         this._searchNameInput = new MTextInput2();
         this._searchNameInput.enableInput = true;
         this._searchNameInput.maxChars = 16;
         this._searchNameInput.setSize(240,24);
         this._searchNameInput.align = "left";
         this._searchNameInput.x = 16;
         this._searchNameInput.y = 36;
         panel.addChild(this._searchNameInput);
         sBtn = BaseUtil.getButton("搜索");
         sBtn.width = 80;
         sBtn.x = 266;
         sBtn.y = 34;
         sBtn.addEventListener(MouseEvent.CLICK,this.onSearchTarget,false,0,true);
         panel.addChild(sBtn);
         panel.addChild(this.tf("10秒内最多2次",11,MUTED,false,356,38,120));
         this._targetInfoTf = this.tf("未选择目标",12,TEXT,false,490,38,380);
         panel.addChild(this._targetInfoTf);
         this._searchResult = new Sprite();
         this._searchResultPane = new ScrollPane();
         this._searchResultPane.x = 16;
         this._searchResultPane.y = 68;
         this._searchResultPane.width = 856;
         this._searchResultPane.height = SEARCH_VIEW_H;
         this._searchResultPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this._searchResultPane.verticalScrollPolicy = ScrollPolicy.AUTO;
         this._searchResultPane.verticalLineScrollSize = SEARCH_ROW_H;
         this._searchResultPane.source = this._searchResult;
         panel.addChild(this._searchResultPane);
         this.renderPublishSearchResults();
         var rewardCondSep:Shape = new Shape();
         rewardCondSep.graphics.lineStyle(1,ACCENT,0.55);
         rewardCondSep.graphics.moveTo(16,300);
         rewardCondSep.graphics.lineTo(872,300);
         panel.addChild(rewardCondSep);
         panel.addChild(this.tf("② 奖励与条件",14,GOLD,true,16,310,300));
         panel.addChild(this.tf("金币",12,MUTED,false,16,338,40));
         this._goldInput = this.makeStyledInput(56,336,120,24,12);
         this._goldInput.restrict = "0-9";
         this._goldInput.text = "10000";
         panel.addChild(this._goldInput);
         panel.addChild(this.tf("元宝",12,MUTED,false,190,338,40));
         this._ybInput = this.makeStyledInput(230,336,100,24,10);
         this._ybInput.restrict = "0-9";
         this._ybInput.text = "0";
         panel.addChild(this._ybInput);
         panel.addChild(this.tf("击杀",12,MUTED,false,350,338,40));
         this._killsInput = this.makeStyledInput(390,336,60,24,4);
         this._killsInput.restrict = "0-9";
         this._killsInput.text = "1";
         panel.addChild(this._killsInput);
         panel.addChild(this.tf("时限",12,MUTED,false,470,338,40));
         i = 0;
         while(i < DURATIONS.length)
         {
            duration = DURATIONS[i];
            dBtn = BaseUtil.getButton(String(duration.label));
            dBtn.name = String(duration.value);
            dBtn.width = 42;
            dBtn.x = 510 + i * 45;
            dBtn.y = 334;
            dBtn.addEventListener(MouseEvent.CLICK,this.onDurationClick,false,0,true);
            panel.addChild(dBtn);
            this._durationBtns.push(dBtn);
            i++;
         }
         this._durationHours = 24;
         this._anonymousCheck = new MCheckBoxF();
         this._anonymousCheck.x = 742;
         this._anonymousCheck.y = 336;
         this._anonymousCheck.text = "是否匿名";
         this._anonymousCheck.textColor = 16777215;
         this._anonymousCheck.selected = false;
         panel.addChild(this._anonymousCheck);
         panel.addChild(this.tf("③ 奖励道具（整格上架 · 绑定不可用 · 点击格子清除）",12,MUTED,false,16,370,560));
         i = 0;
         while(i < 6)
         {
            cell = new SimpleItemCell(true,true);
            cell.x = 16 + i * 56;
            cell.y = 392;
            cell.dropItemFun = this.onDropRewardItem;
            cell.clickFun = this.onClickRewardCell;
            panel.addChild(cell);
            this._rewardCells.push(cell);
            this._rewardSlots.push(null);
            i++;
         }
         panel.addChild(this.tf("完成留言",12,MUTED,false,354,398,70));
         this._messageInput = this.makeStyledInput(420,392,450,24,60);
         panel.addChild(this._messageInput);
         this._publishHintTf = this.tf("发布与接取各需500元宝保证金；奖励完成结算扣10%运营费。",12,TEXT,false,16,446,560);
         this._publishHintTf.wordWrap = true;
         this._publishHintTf.multiline = true;
         this._publishHintTf.height = 20;
         panel.addChild(this._publishHintTf);
         this._publishBtn = BaseUtil.getButton("发布悬赏");
         this._publishBtn.width = 130;
         this._publishBtn.x = 700;
         this._publishBtn.y = 470;
         this._publishBtn.addEventListener(MouseEvent.CLICK,this.onPublishClick,false,0,true);
         panel.addChild(this._publishBtn);
         var clearBtn:MButton3 = BaseUtil.getButton("清空道具");
         clearBtn.width = 100;
         clearBtn.x = 590;
         clearBtn.y = 470;
         clearBtn.addEventListener(MouseEvent.CLICK,this.onClearRewards,false,0,true);
         panel.addChild(clearBtn);
      }
      
      private function createMinePanel() : void
      {
         var panel:Sprite = new Sprite();
         panel.x = 16;
         panel.y = 60;
         addChild(panel);
         this._panels.push(panel);
         panel.addChild(this.card(0,0,430,518,1315860,0.92,4473924,0.55));
         panel.addChild(this.card(440,0,448,518,1315860,0.92,ACCENT,0.35));
         panel.addChild(this.tf("我发布的悬赏",14,GOLD,true,16,12,200));
         this._minePublishPrevBtn = BaseUtil.getButton("上页");
         this._minePublishPrevBtn.width = 50;
         this._minePublishPrevBtn.x = 246;
         this._minePublishPrevBtn.y = 8;
         this._minePublishPrevBtn.addEventListener(MouseEvent.CLICK,this.onMinePublishPrev,false,0,true);
         panel.addChild(this._minePublishPrevBtn);
         this._minePublishPageTf = this.tf("1/1",11,TEXT,false,298,12,64,"center");
         panel.addChild(this._minePublishPageTf);
         this._minePublishNextBtn = BaseUtil.getButton("下页");
         this._minePublishNextBtn.width = 50;
         this._minePublishNextBtn.x = 365;
         this._minePublishNextBtn.y = 8;
         this._minePublishNextBtn.addEventListener(MouseEvent.CLICK,this.onMinePublishNext,false,0,true);
         panel.addChild(this._minePublishNextBtn);
         this._minePublishContent = new Sprite();
         this._minePublishContent.x = 12;
         this._minePublishContent.y = 42;
         panel.addChild(this._minePublishContent);
         var mineSep:Shape = new Shape();
         mineSep.graphics.lineStyle(1,ACCENT,0.55);
         mineSep.graphics.moveTo(12,250);
         mineSep.graphics.lineTo(418,250);
         panel.addChild(mineSep);
         panel.addChild(this.tf("我接取的悬赏",14,GOLD,true,16,258,200));
         this._mineAcceptPrevBtn = BaseUtil.getButton("上页");
         this._mineAcceptPrevBtn.width = 50;
         this._mineAcceptPrevBtn.x = 246;
         this._mineAcceptPrevBtn.y = 254;
         this._mineAcceptPrevBtn.addEventListener(MouseEvent.CLICK,this.onMineAcceptPrev,false,0,true);
         panel.addChild(this._mineAcceptPrevBtn);
         this._mineAcceptPageTf = this.tf("1/1",11,TEXT,false,298,258,64,"center");
         panel.addChild(this._mineAcceptPageTf);
         this._mineAcceptNextBtn = BaseUtil.getButton("下页");
         this._mineAcceptNextBtn.width = 50;
         this._mineAcceptNextBtn.x = 365;
         this._mineAcceptNextBtn.y = 254;
         this._mineAcceptNextBtn.addEventListener(MouseEvent.CLICK,this.onMineAcceptNext,false,0,true);
         panel.addChild(this._mineAcceptNextBtn);
         this._mineAcceptContent = new Sprite();
         this._mineAcceptContent.x = 12;
         this._mineAcceptContent.y = 288;
         panel.addChild(this._mineAcceptContent);
         panel.addChild(this.tf("悬赏详情",14,GOLD,true,456,12,200));
         this._mineDetailContent = new Sprite();
         this._mineDetailContent.x = 452;
         this._mineDetailContent.y = 38;
         panel.addChild(this._mineDetailContent);
         this.clearDetailPane(this._mineDetailContent,"选择一条查看详情");
         var mineRewardSep:Shape = new Shape();
         mineRewardSep.graphics.lineStyle(1,ACCENT,0.45);
         mineRewardSep.graphics.moveTo(452,326);
         mineRewardSep.graphics.lineTo(876,326);
         panel.addChild(mineRewardSep);
         panel.addChild(this.tf("奖励道具",12,GOLD,true,456,334,200));
         this._mineRewardHolder = new Sprite();
         this._mineRewardHolder.x = 456;
         this._mineRewardHolder.y = 358;
         panel.addChild(this._mineRewardHolder);
         this._mineCancelBtn = BaseUtil.getButton("取消发布");
         this._mineCancelBtn.width = 110;
         this._mineCancelBtn.x = 456;
         this._mineCancelBtn.y = 470;
         this._mineCancelBtn.addEventListener(MouseEvent.CLICK,this.onMineCancel,false,0,true);
         panel.addChild(this._mineCancelBtn);
         this._mineAbortBtn = BaseUtil.getButton("放弃接取");
         this._mineAbortBtn.width = 110;
         this._mineAbortBtn.x = 580;
         this._mineAbortBtn.y = 470;
         this._mineAbortBtn.addEventListener(MouseEvent.CLICK,this.onMineAbort,false,0,true);
         panel.addChild(this._mineAbortBtn);
         this._mineClaimBtn = BaseUtil.getButton("领取奖励");
         this._mineClaimBtn.width = 110;
         this._mineClaimBtn.x = 704;
         this._mineClaimBtn.y = 470;
         this._mineClaimBtn.addEventListener(MouseEvent.CLICK,this.onMineClaim,false,0,true);
         panel.addChild(this._mineClaimBtn);
         var mineRefresh:MButton3 = BaseUtil.getButton("刷新");
         mineRefresh.width = 70;
         mineRefresh.x = 800;
         mineRefresh.y = 10;
         mineRefresh.addEventListener(MouseEvent.CLICK,this.onMineRefresh,false,0,true);
         panel.addChild(mineRefresh);
      }
      
      private function selectTab(param1:int) : void
      {
         this.selectTabQuiet(param1);
         if(param1 == 0 && this._listLoaded)
         {
            return;
         }
         this.refreshCurrentTab();
      }
      
      private function selectTabQuiet(param1:int) : void
      {
         var i:int = 0;
         this._selectedTab = param1;
         i = 0;
         while(i < this._panels.length)
         {
            this._panels[i].visible = i == param1;
            i++;
         }
         if(this._tabBar && this._tabBar.selectedIndex != param1)
         {
            this._ignoreTabSelect = true;
            this._tabBar.selectedIndex = param1;
            this._ignoreTabSelect = false;
         }
      }
      
      private function refreshCurrentTab() : void
      {
         if(this._selectedTab == 0)
         {
            API.client.requestBountyList(this._listFilter,this.readInputText(this._listKeywordInput),this._listPage);
         }
         else if(this._selectedTab == 1)
         {
            this.revalidateRewardSlots(true);
            if(!this._selectedTarget)
            {
               this._statusTf.text = "搜索目标角色后发布悬赏";
            }
         }
         else if(this._selectedTab == 2)
         {
            API.client.requestBountyMine();
         }
      }
      
      private function onTabBarSelect(param1:Event) : void
      {
         if(this._ignoreTabSelect || !this._tabBar)
         {
            return;
         }
         this.selectTab(this._tabBar.selectedIndex);
      }
      
      public function setListData(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         this._listPage = int(param1.page);
         this._listTotal = int(param1.total);
         this._listFilter = int(param1.filterType);
         this._listItems = param1.items is Array ? param1.items as Array : [];
         this._listLoaded = true;
         if(this._listCountTf)
         {
            this._listCountTf.text = "共 " + this._listTotal + " 条悬赏";
         }
         this._listPageTf.text = "第" + (this._listPage + 1) + "页 / 共" + Math.max(1,Math.ceil(this._listTotal / PAGE_SIZE)) + "页";
         if(this._listPrevBtn)
         {
            this._listPrevBtn.enabled = this._listPage > 0;
         }
         if(this._listNextBtn)
         {
            this._listNextBtn.enabled = (this._listPage + 1) * PAGE_SIZE < this._listTotal;
         }
         this.renderList();
         if(this._selectedBounty)
         {
            this.showDetail(this.findListItem(this._selectedBounty.bountyId) || this._selectedBounty);
         }
      }
      
      public function setData(param1:Object) : void
      {
         this.setListData(param1);
      }
      
      public function setSearchResults(param1:Array) : void
      {
         this._searchResults = param1 ? param1 : [];
         if(this._selectedTab != 1)
         {
            this.selectTabQuiet(1);
         }
         this.renderPublishSearchResults();
         if(this._searchResults.length > 0)
         {
            this._statusTf.text = "找到 " + this._searchResults.length + " 名角色，点击「选择」";
            API.ui.addNotice("找到 " + this._searchResults.length + " 名角色");
         }
         else
         {
            this._statusTf.text = "未找到匹配角色";
            API.ui.addNotice("未找到匹配角色");
         }
      }
      
      public function onTargetPicked(param1:Object) : void
      {
         this.setSelectedTarget(param1);
      }
      
      public function setSelectedTarget(param1:Object) : void
      {
         this._selectedTarget = param1;
         if(this._selectedTab != 1)
         {
            this.selectTabQuiet(1);
         }
         if(this._selectedTarget)
         {
            if(this._targetInfoTf)
            {
               this._targetInfoTf.text = "已选：【" + this._selectedTarget.name + "】 Lv." + this._selectedTarget.level + "  职业：" + this.jobNameOf(this._selectedTarget.job) + (this._selectedTarget.online ? "  在线" : "  离线");
               this._targetInfoTf.textColor = GOLD;
            }
            if(this._statusTf)
            {
               this._statusTf.text = "已选择 " + this._selectedTarget.name;
            }
         }
         else if(this._targetInfoTf)
         {
            this._targetInfoTf.text = "未选择目标";
            this._targetInfoTf.textColor = TEXT;
         }
      }
      
      private function renderPublishSearchResults() : void
      {
         var i:int = 0;
         if(!this._searchResult)
         {
            return;
         }
         while(this._searchResult.numChildren > 0)
         {
            this._searchResult.removeChildAt(0);
         }
         this._searchPickMap = new Dictionary(true);
         this._searchResult.graphics.clear();
         this._searchResult.graphics.beginFill(0,0);
         if(!this._searchResults || this._searchResults.length == 0)
         {
            this._searchResult.graphics.drawRect(0,0,830,SEARCH_VIEW_H);
            this._searchResult.graphics.endFill();
            this._searchResult.addChild(this.tf("请输入角色名，点击搜索",12,MUTED,false,280,70,300,"center"));
            if(this._searchResultPane)
            {
               this._searchResultPane.update();
            }
            return;
         }
         i = 0;
         while(i < this._searchResults.length)
         {
            this.addPublishSearchRow(this._searchResults[i],0,i * SEARCH_ROW_H);
            i++;
         }
         this._searchResult.graphics.drawRect(0,0,830,Math.max(SEARCH_VIEW_H,this._searchResults.length * SEARCH_ROW_H));
         this._searchResult.graphics.endFill();
         if(this._searchResultPane)
         {
            this._searchResultPane.update();
            this._searchResultPane.verticalScrollPosition = 0;
         }
      }
      
      private function addPublishSearchRow(param1:Object, param2:Number, param3:Number) : void
      {
         var charId:int = int(param1.charId != null ? param1.charId : param1.id);
         var row:Sprite = new Sprite();
         var pick:MButton3 = null;
         var state:String = null;
         row.x = param2;
         row.y = param3;
         row.graphics.lineStyle(1,ACCENT,0.3);
         row.graphics.beginFill(2232845,0.92);
         row.graphics.drawRoundRect(0,0,830,SEARCH_ROW_H - 4,8,8);
         row.graphics.endFill();
         row.addEventListener(MouseEvent.MOUSE_OVER,this.onSearchRowOver,false,0,true);
         row.addEventListener(MouseEvent.MOUSE_OUT,this.onSearchRowOut,false,0,true);
         this._searchResult.addChild(row);
         row.addChild(this.tf(String(param1.name) + "  Lv." + param1.level,13,GOLD,true,12,6,300));
         state = param1.online ? (int(param1.channelId) > 0 ? param1.channelId + "线 在线" : "在线") : "离线";
         row.addChild(this.tf("职业：" + this.jobNameOf(param1.job) + "  ·  " + state,11,MUTED,false,12,26,400));
         row.addChild(this.tf(state,12,param1.online ? 6732650 : MUTED,false,420,14,120,"center"));
         pick = BaseUtil.getButton("选择");
         pick.width = 78;
         pick.x = 720;
         pick.y = 10;
         this._searchPickMap[pick] = {
            "id":charId,
            "charId":charId,
            "name":param1.name,
            "level":param1.level,
            "job":param1.job,
            "online":param1.online,
            "channelId":param1.channelId
         };
         pick.addEventListener(MouseEvent.CLICK,this.onPickSearchTarget,false,0,true);
         row.addChild(pick);
      }
      
      private function onSearchRowOver(param1:MouseEvent) : void
      {
         Sprite(param1.currentTarget).filters = [new GlowFilter(ACCENT,0.8,5,5,2)];
      }
      
      private function onSearchRowOut(param1:MouseEvent) : void
      {
         Sprite(param1.currentTarget).filters = [];
      }
      
      private function onPickSearchTarget(param1:MouseEvent) : void
      {
         var data:Object = this._searchPickMap[param1.currentTarget];
         if(!data)
         {
            return;
         }
         this.setSelectedTarget(data);
         API.ui.addNotice("已选择目标：【" + data.name + "】");
      }
      
      private function onSearchTarget(param1:MouseEvent) : void
      {
         var name:String = "";
         var now:int = 0;
         if(this._searchNameInput)
         {
            try
            {
               name = this._searchNameInput.text ? this._searchNameInput.text : "";
            }
            catch(e1:Error)
            {
               name = "";
            }
            if((!name || name.length == 0) && this._searchNameInput.textField)
            {
               name = this._searchNameInput.textField.text ? this._searchNameInput.textField.text : "";
            }
         }
         name = name.replace(/^\s+|\s+$/g,"");
         if(!name || name.length < 1)
         {
            API.ui.addNotice("请输入角色名");
            return;
         }
         now = getTimer();
         while(this._searchTimes.length > 0 && now - int(this._searchTimes[0]) >= 10000)
         {
            this._searchTimes.shift();
         }
         if(this._searchTimes.length >= 2)
         {
            API.ui.addNotice("搜索过于频繁，10秒内最多搜索2次");
            return;
         }
         this._searchTimes.push(now);
         this._statusTf.text = "正在搜索「" + name + "」…";
         this._selectedTarget = null;
         if(this._targetInfoTf)
         {
            this._targetInfoTf.text = "未选择目标";
            this._targetInfoTf.textColor = TEXT;
         }
         API.client.requestBountySearchTarget(name);
      }
      
      public function setMineData(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         this._minePublish = param1.published is Array ? param1.published as Array : [];
         this._mineAccept = param1.accepted is Array ? param1.accepted as Array : [];
         this._minePublishPage = Math.min(this._minePublishPage,Math.max(0,Math.ceil(this._minePublish.length / MINE_PAGE_SIZE) - 1));
         this._mineAcceptPage = Math.min(this._mineAcceptPage,Math.max(0,Math.ceil(this._mineAccept.length / MINE_PAGE_SIZE) - 1));
         this._statusTf.text = "发布 " + this._minePublish.length + " · 接取 " + this._mineAccept.length;
         this.renderMine();
         if(this._mineSelected)
         {
            var still:Object = this.findMineItem(this._mineSelected.bountyId);
            if(still)
            {
               this.showMineDetail(still,this._mineIsPublish);
            }
            else
            {
               this._mineSelected = null;
               this.clearDetailPane(this._mineDetailContent,"选择一条查看详情");
               this.clearHolder(this._mineRewardHolder);
               this._mineCancelBtn.enabled = false;
               this._mineAbortBtn.enabled = false;
               this._mineClaimBtn.enabled = false;
            }
         }
      }
      
      public function onOpResult(param1:int, param2:Number, param3:String) : void
      {
         if(param3)
         {
            this._statusTf.text = param3;
         }
         if(param1 == 0)
         {
            this._listPage = 0;
            this._listFilter = 0;
            if(this._listKeywordInput)
            {
               this._listKeywordInput.text = "";
            }
            this._selectedBounty = null;
            this._selectedListRow = null;
            this.clearDetailPane(this._detailContent,"请选择左侧一条悬赏查看详情");
            this.clearHolder(this._detailRewardHolder);
            this._acceptBtn.enabled = false;
            this._claimBtn.enabled = false;
            API.client.requestBountyList(0,"",0);
         }
         else
         {
            this.refreshCurrentTab();
         }
      }
      
      public function onProgress(param1:Number, param2:int, param3:int, param4:Boolean) : void
      {
         this._statusTf.text = "悬赏进度 " + param2 + "/" + param3 + (param4 ? " 可领取" : "");
         if(param4 && (this._selectedTab == 0 || this._selectedTab == 2))
         {
            this.refreshCurrentTab();
         }
      }
      
      public function onComplete(param1:Object) : void
      {
         if(param1)
         {
            this._statusTf.text = "已完成对【" + param1.targetName + "】的悬赏，请领取奖励";
         }
      }
      
      public function onPublisherNotify(param1:int, param2:Number, param3:String, param4:String) : void
      {
         if(param1 == 1)
         {
            this._statusTf.text = "悬赏被【" + param3 + "】完成";
         }
         else if(param1 == 2)
         {
            this._statusTf.text = "悬赏已过期";
         }
         if(this._selectedTab == 2)
         {
            API.client.requestBountyMine();
         }
      }
      
      private function renderList() : void
      {
         var i:int = 0;
         var row:Sprite = null;
         while(this._listContent.numChildren > 0)
         {
            this._listContent.removeChildAt(0);
         }
         this._selectedListRow = null;
         this._listRowDataMap = new Dictionary(true);
         this._listEmptyTf.visible = this._listItems.length == 0;
         i = 0;
         while(i < this._listItems.length && i < 5)
         {
            row = this.buildListRow(this._listItems[i],i,false);
            row.y = i * ROW_H;
            this._listContent.addChild(row);
            i++;
         }
      }
      
      private function buildListRow(param1:Object, param2:int, param3:Boolean, param4:Boolean = false) : Sprite
      {
         var row:Sprite = new Sprite();
         var bg:Shape = new Shape();
         var w:Number = param4 ? 400 : 540;
         var selected:Boolean = false;
         var statusStr:String = this.formatStatus(param1);
         var pubName:String = param1.publisherName || "?";
         var faceId:int = int(param1.targetFace);
         var head:PortraitHead = null;
         var faceBox:Sprite = null;
         var textX:Number = 70;
         var indexBase:int = 0;
         var indexNo:int = 0;
         var killed:Boolean = false;
         var xMark:TextField = null;
         if(param4)
         {
            selected = this._mineSelected && Number(this._mineSelected.bountyId) == Number(param1.bountyId);
         }
         else
         {
            selected = this._selectedBounty && Number(this._selectedBounty.bountyId) == Number(param1.bountyId);
         }
         this.drawRowBackground(bg,selected,param2,param4);
         row.addChild(bg);
         this._rowVisualMap[row] = {
            "bg":bg,
            "index":param2,
            "compact":param4
         };
         if(selected)
         {
            if(param4)
            {
               this._selectedMineRow = row;
            }
            else
            {
               this._selectedListRow = row;
            }
         }
         if(!param4)
         {
            indexBase = this._listPage * PAGE_SIZE;
            indexNo = indexBase + param2 + 1;
            row.addChild(this.tf(String(indexNo) + ".",12,GOLD,true,8,24,28,"center"));
            textX = 92;
         }
         faceBox = new Sprite();
         faceBox.x = param4 ? 12 : 38;
         faceBox.y = 8;
         faceBox.graphics.lineStyle(1,ACCENT,0.5);
         faceBox.graphics.beginFill(1118481,0.85);
         faceBox.graphics.drawRoundRect(0,0,50,50,6,6);
         faceBox.graphics.endFill();
         row.addChild(faceBox);
         if(faceId > 0)
         {
            head = new PortraitHead(false,48,48,PortraitHead.TYPE_CHAR);
            head.skin = faceId;
            head.x = 1;
            head.y = 1;
            faceBox.addChild(head);
         }
         else
         {
            faceBox.addChild(this.tf("?",16,MUTED,true,0,14,50,"center"));
         }
         killed = int(param1.maxKillCount) > 0 || int(param1.myKillCount) > 0 || int(param1.status) == 2 || Boolean(param1.winnerId);
         if(killed)
         {
            xMark = this.tf("✕",22,16724787,true,-2,-4,54,"center");
            xMark.filters = [new GlowFilter(0,1,3,3,4)];
            faceBox.addChild(xMark);
         }
         row.addChild(this.tf(String(param1.targetName || "?"),14,GOLD,true,textX,8,param4 ? 200 : 250));
         row.addChild(this.tf(statusStr,12,this.statusColorOf(param1),false,w - 130,10,118,"right"));
         row.addChild(this.tf("发布悬赏者：" + pubName,12,TEXT,false,textX,32,param4 ? 200 : 280));
         row.addChild(this.tf(this.formatExpire(param1.expireAtUtc),12,TEXT,false,w - 130,34,118,"right"));
         row.buttonMode = true;
         row.mouseChildren = true;
         if(param4)
         {
            this._mineRowDataMap[row] = {
               "bountyData":param1,
               "isPublish":param3
            };
         }
         else
         {
            this._listRowDataMap[row] = {
               "bountyData":param1,
               "isPublish":param3
            };
         }
         row.addEventListener(MouseEvent.CLICK,this.onListRowClick,false,0,true);
         return row;
      }
      
      private function onListRowClick(param1:MouseEvent) : void
      {
         var info:Object = this._listRowDataMap[param1.currentTarget];
         var data:Object = info ? info.bountyData : null;
         if(!data)
         {
            return;
         }
         this.setRowSelected(this._selectedListRow,false);
         this._selectedListRow = param1.currentTarget as Sprite;
         this.setRowSelected(this._selectedListRow,true);
         this._selectedBounty = data;
         this.showDetail(data);
      }
      
      private function drawRowBackground(param1:Shape, param2:Boolean, param3:int, param4:Boolean) : void
      {
         var w:Number = param4 ? 400 : 540;
         param1.graphics.clear();
         param1.graphics.beginFill(param2 ? 2232845 : (param3 % 2 == 0 ? 1973790 : 1513239),0.96);
         param1.graphics.lineStyle(1,param2 ? ACCENT : 4473924,param2 ? 1 : 0.7);
         param1.graphics.drawRoundRect(0,0,w,(param4 ? MINE_ROW_H : ROW_H) - 6,8,8);
         param1.graphics.endFill();
         param1.graphics.lineStyle(0,0,0);
         param1.graphics.beginFill(param2 ? ACCENT : GOLD,param2 ? 0.95 : 0.55);
         param1.graphics.drawRoundRect(0,0,4,(param4 ? MINE_ROW_H : ROW_H) - 6,2,2);
         param1.graphics.endFill();
      }
      
      private function setRowSelected(param1:Sprite, param2:Boolean) : void
      {
         var visual:Object = param1 ? this._rowVisualMap[param1] : null;
         if(!visual || !visual.bg)
         {
            return;
         }
         this.drawRowBackground(visual.bg as Shape,param2,int(visual.index),Boolean(visual.compact));
      }
      
      private function clearDetailPane(param1:Sprite, param2:String) : void
      {
         this.clearHolder(param1);
         if(param1)
         {
            param1.addChild(this.tf(param2,12,MUTED,false,4,8,290));
         }
      }
      
      private function addDetailField(param1:Sprite, param2:String, param3:String, param4:Number, param5:Boolean = true, param6:uint = 0) : Number
      {
         var line:Shape = null;
         var valueColor:uint = param6 != 0 ? param6 : TEXT;
         param1.addChild(this.tf(param2,12,GOLD,true,4,param4,90));
         param1.addChild(this.tf(param3,12,valueColor,false,100,param4,210));
         param4 += 22;
         if(param5)
         {
            line = new Shape();
            line.graphics.lineStyle(1,ACCENT,0.35);
            line.graphics.moveTo(4,param4);
            line.graphics.lineTo(300,param4);
            param1.addChild(line);
            param4 += 6;
         }
         return param4;
      }
      
      private function fillDetailFields(param1:Sprite, param2:Object, param3:String = "") : void
      {
         var y:Number = 0;
         this.clearHolder(param1);
         if(!param2)
         {
            this.clearDetailPane(param1,"请选择一条悬赏");
            return;
         }
         if(param3 && param3.length > 0)
         {
            param1.addChild(this.tf(param3,11,ACCENT,true,4,y,290));
            y += 20;
         }
         y = this.addDetailField(param1,"目标角色",String(param2.targetName || "?"),y);
         y = this.addDetailField(param1,"发布玩家",String(param2.publisherName || "?"),y);
         y = this.addDetailField(param1,"奖励内容",this.formatReward(param2),y);
         y = this.addDetailField(param1,"悬赏留言",param2.completionMessage ? String(param2.completionMessage) : "无",y);
         y = this.addDetailField(param1,"击杀要求",String(param2.requiredKills) + " 次",y);
         y = this.addDetailField(param1,"接取状态",this.formatAcceptState(param2),y);
         y = this.addDetailField(param1,"当前状态",this.formatStatus(param2),y,true,this.statusColorOf(param2));
         y = this.addDetailField(param1,"截止时间",this.formatExpire(param2.expireAtUtc),y,int(param2.myAcceptStatus) == 1 || Boolean(param2.winnerName));
         if(int(param2.myAcceptStatus) == 1)
         {
            y = this.addDetailField(param1,"我的进度",param2.myKillCount + "/" + param2.requiredKills,y,Boolean(param2.winnerName));
         }
         if(param2.winnerName)
         {
            this.addDetailField(param1,"完成玩家",String(param2.winnerName) + (param2.claimed ? "（已领）" : "（待领）"),y,false);
         }
      }
      
      private function showDetail(param1:Object) : void
      {
         var viewerId:int = this.myCharId();
         if(!param1)
         {
            this.clearDetailPane(this._detailContent,"请选择左侧一条悬赏查看详情");
            this.clearHolder(this._detailRewardHolder);
            return;
         }
         this.fillDetailFields(this._detailContent,param1);
         this.renderRewardIcons(this._detailRewardHolder,param1.items);
         this._acceptBtn.enabled = int(param1.status) == 1 && int(param1.myAcceptStatus) != 1 && int(param1.acceptCount) <= 0 && (viewerId <= 0 || int(param1.publisherId) != viewerId) && (viewerId <= 0 || int(param1.targetId) != viewerId);
         this._claimBtn.enabled = int(param1.status) == 2 && int(param1.winnerId) == this.myCharId() && !param1.claimed;
      }
      
      private function onDropRewardItem(param1:ItemData, param2:SimpleItemCell) : void
      {
         var idx:int = this._rewardCells.indexOf(param2);
         var bagSlot:int = 0;
         var live:ItemData = null;
         var qty:int = 0;
         if(idx < 0)
         {
            return;
         }
         if(param1 == null)
         {
            this.clearRewardSlotAt(idx,false);
            return;
         }
         if(!param1.canTrade)
         {
            API.ui.addNotice("绑定道具无法作为悬赏奖励");
            return;
         }
         bagSlot = param1.position;
         if(bagSlot <= 0)
         {
            API.ui.addNotice("只能放入背包中的道具");
            return;
         }
         live = this.getLiveBagItem(bagSlot);
         if(!live)
         {
            API.ui.addNotice("背包中找不到该道具");
            return;
         }
         if(!live.canTrade)
         {
            API.ui.addNotice("绑定道具无法作为悬赏奖励");
            return;
         }
         if(param1.itemId > 0 && live.itemId > 0 && param1.itemId != live.itemId)
         {
            API.ui.addNotice("背包道具已变化，请重新拖入");
            return;
         }
         if(this.isBagSlotUsedInRewards(bagSlot,idx))
         {
            API.ui.addNotice("该道具已在奖励槽中，不能重复放入");
            return;
         }
         qty = this.readItemQty(live);
         if(qty <= 0)
         {
            API.ui.addNotice("道具数量无效");
            return;
         }
         this._rewardSlots[idx] = {
            "slot":bagSlot,
            "itemId":(live.itemId > 0 ? live.itemId : live.id),
            "uniqueId":this.readItemUniqueId(live),
            "qty":qty,
            "itemData":live
         };
         param2.itemData = live;
         this.applyRewardCount(param2,qty);
      }
      
      private function onClickRewardCell(param1:ItemData) : void
      {
         var i:int = 0;
         var cell:SimpleItemCell = null;
         i = 0;
         while(i < this._rewardCells.length)
         {
            cell = this._rewardCells[i] as SimpleItemCell;
            if(cell && cell.itemData == param1)
            {
               this.clearRewardSlotAt(i,true);
               return;
            }
            i++;
         }
      }
      
      private function onClearRewards(param1:MouseEvent) : void
      {
         var i:int = 0;
         i = 0;
         while(i < this._rewardSlots.length)
         {
            this.clearRewardSlotAt(i,false);
            i++;
         }
      }
      
      private function clearRewardSlotAt(param1:int, param2:Boolean) : void
      {
         var cell:SimpleItemCell = null;
         if(param1 < 0 || param1 >= this._rewardSlots.length)
         {
            return;
         }
         this._rewardSlots[param1] = null;
         cell = this._rewardCells[param1] as SimpleItemCell;
         if(cell)
         {
            cell.itemData = null;
            if(cell.countLabel)
            {
               cell.countLabel.text = " ";
            }
         }
      }
      
      private function isBagSlotUsedInRewards(param1:int, param2:int = -1) : Boolean
      {
         var i:int = 0;
         var other:Object = null;
         i = 0;
         while(i < this._rewardSlots.length)
         {
            other = this._rewardSlots[i];
            if(i != param2 && other && int(other.slot) == param1)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      private function getLiveBagItem(param1:int) : ItemData
      {
         var raw:* = null;
         if(param1 <= 0)
         {
            return null;
         }
         try
         {
            if(API.dataCenter)
            {
               raw = API.dataCenter.getItemBySlot(param1,0);
            }
         }
         catch(e:Error)
         {
            raw = null;
         }
         if(!raw)
         {
            return null;
         }
         if(raw is ItemData)
         {
            return raw as ItemData;
         }
         try
         {
            return ItemFactory.IItem2ItemData(raw);
         }
         catch(e2:Error)
         {
         }
         return null;
      }
      
      private function readItemQty(param1:ItemData) : int
      {
         var q:int = 0;
         if(!param1)
         {
            return 0;
         }
         q = param1.count;
         if(q <= 0)
         {
            q = param1.quantity;
         }
         return q > 0 ? q : 0;
      }
      
      private function readItemUniqueId(param1:ItemData) : Number
      {
         if(!param1)
         {
            return 0;
         }
         try
         {
            return param1.uniqueId;
         }
         catch(e:Error)
         {
         }
         return 0;
      }
      
      private function revalidateRewardSlots(param1:Boolean = true) : Boolean
      {
         var i:int = 0;
         var slot:Object = null;
         var live:ItemData = null;
         var bagSlot:int = 0;
         var itemId:int = 0;
         var liveId:int = 0;
         var qty:int = 0;
         var uid:Number = 0;
         var seen:Object = {};
         var dirty:Boolean = false;
         var cell:SimpleItemCell = null;
         i = 0;
         while(i < this._rewardSlots.length)
         {
            slot = this._rewardSlots[i];
            if(!slot)
            {
               i++;
            }
            else
            {
               bagSlot = int(slot.slot);
               if(bagSlot <= 0)
               {
                  this.clearRewardSlotAt(i,false);
                  dirty = true;
                  i++;
               }
               else if(seen[bagSlot])
               {
                  this.clearRewardSlotAt(i,false);
                  dirty = true;
                  i++;
               }
               else
               {
                  live = this.getLiveBagItem(bagSlot);
                  if(!live || !live.canTrade)
                  {
                     this.clearRewardSlotAt(i,false);
                     dirty = true;
                     i++;
                  }
                  else
                  {
                     liveId = live.itemId > 0 ? live.itemId : live.id;
                     itemId = int(slot.itemId);
                     if(itemId > 0 && liveId > 0 && itemId != liveId)
                     {
                        this.clearRewardSlotAt(i,false);
                        dirty = true;
                        i++;
                     }
                     else
                     {
                        uid = this.readItemUniqueId(live);
                        if(Number(slot.uniqueId) != 0 && uid != 0 && Number(slot.uniqueId) != uid)
                        {
                           this.clearRewardSlotAt(i,false);
                           dirty = true;
                           i++;
                        }
                        else
                        {
                           qty = this.readItemQty(live);
                           if(qty <= 0)
                           {
                              this.clearRewardSlotAt(i,false);
                              dirty = true;
                              i++;
                           }
                           else
                           {
                              if(int(slot.qty) != qty)
                              {
                                 dirty = true;
                              }
                              slot.qty = qty;
                              slot.itemId = liveId;
                              slot.uniqueId = uid;
                              slot.itemData = live;
                              seen[bagSlot] = true;
                              cell = this._rewardCells[i] as SimpleItemCell;
                              if(cell)
                              {
                                 cell.itemData = live;
                                 this.applyRewardCount(cell,qty);
                              }
                              i++;
                           }
                        }
                     }
                  }
               }
            }
         }
         if(dirty && param1)
         {
            API.ui.addNotice("部分奖励道具已失效（拆分/移动/消耗），请重新放入");
         }
         return !dirty;
      }
      
      private function collectPublishRewardItems() : Array
      {
         var items:Array = [];
         var i:int = 0;
         var slot:Object = null;
         var bagSlot:int = 0;
         var live:ItemData = null;
         var qty:int = 0;
         var liveId:int = 0;
         var uid:Number = 0;
         var seen:Object = {};
         this.revalidateRewardSlots(true);
         i = 0;
         while(i < this._rewardSlots.length)
         {
            slot = this._rewardSlots[i];
            if(!slot)
            {
               i++;
            }
            else
            {
               bagSlot = int(slot.slot);
               if(bagSlot <= 0 || seen[bagSlot])
               {
                  API.ui.addNotice("奖励道具异常，请清空后重新放入");
                  return null;
               }
               live = this.getLiveBagItem(bagSlot);
               if(!live)
               {
                  API.ui.addNotice("奖励道具已不在背包中，请重新放入");
                  return null;
               }
               if(!live.canTrade)
               {
                  API.ui.addNotice("绑定道具无法作为悬赏奖励");
                  return null;
               }
               liveId = live.itemId > 0 ? live.itemId : live.id;
               if(int(slot.itemId) > 0 && liveId > 0 && int(slot.itemId) != liveId)
               {
                  API.ui.addNotice("奖励格道具已变化，请重新放入");
                  return null;
               }
               uid = this.readItemUniqueId(live);
               if(Number(slot.uniqueId) != 0 && uid != 0 && Number(slot.uniqueId) != uid)
               {
                  API.ui.addNotice("奖励道具已拆分或替换，请重新放入");
                  return null;
               }
               qty = this.readItemQty(live);
               if(qty <= 0)
               {
                  API.ui.addNotice("奖励道具数量无效");
                  return null;
               }
               seen[bagSlot] = true;
               items.push({
                  "slot":bagSlot,
                  "qty":qty
               });
               i++;
            }
         }
         return items;
      }
      
      private function onDurationClick(param1:MouseEvent) : void
      {
         this._durationHours = int(param1.currentTarget.name);
         this._statusTf.text = "时限 " + this._durationHours + " 小时";
      }
      
      private function onPublishClick(param1:MouseEvent) : void
      {
         var gold:Number = 0;
         var yb:int = 0;
         var kills:int = 0;
         var items:Array = null;
         if(!this._selectedTarget)
         {
            API.ui.addNotice("请先搜索并选择目标角色");
            return;
         }
         gold = Number(this.readInputText(this._goldInput));
         yb = int(this.readInputText(this._ybInput));
         kills = int(this.readInputText(this._killsInput));
         if(kills <= 0)
         {
            API.ui.addNotice("击杀次数至少为1");
            return;
         }
         items = this.collectPublishRewardItems();
         if(items == null)
         {
            return;
         }
         if(gold <= 0 && yb <= 0 && items.length == 0)
         {
            API.ui.addNotice("请至少设置金币、元宝或道具奖励");
            return;
         }
         API.client.requestBountyPublish(int(this._selectedTarget.id),gold,yb,kills,this._durationHours,items,this._anonymousCheck && this._anonymousCheck.selected,this.readInputText(this._messageInput));
      }
      
      private function onListSearch(param1:MouseEvent) : void
      {
         this._listPage = 0;
         API.client.requestBountyList(0,this.readInputText(this._listKeywordInput),0);
      }
      
      private function onListRefresh(param1:MouseEvent) : void
      {
         API.client.requestBountyList(this._listFilter,this.readInputText(this._listKeywordInput),this._listPage);
      }
      
      private function onListPrev(param1:MouseEvent) : void
      {
         if(this._listPage > 0)
         {
            --this._listPage;
            API.client.requestBountyList(this._listFilter,this.readInputText(this._listKeywordInput),this._listPage);
         }
      }
      
      private function onListNext(param1:MouseEvent) : void
      {
         if((this._listPage + 1) * PAGE_SIZE < this._listTotal)
         {
            ++this._listPage;
            API.client.requestBountyList(this._listFilter,this.readInputText(this._listKeywordInput),this._listPage);
         }
      }
      
      private function onAcceptClick(param1:MouseEvent) : void
      {
         if(!this._selectedBounty)
         {
            return;
         }
         API.client.requestBountyAccept(Number(this._selectedBounty.bountyId));
      }
      
      private function onClaimClick(param1:MouseEvent) : void
      {
         if(!this._selectedBounty)
         {
            return;
         }
         API.client.requestBountyClaim(Number(this._selectedBounty.bountyId));
      }
      
      private function renderMine() : void
      {
         var i:int = 0;
         var start:int = 0;
         var publishPages:int = Math.max(1,Math.ceil(this._minePublish.length / MINE_PAGE_SIZE));
         var acceptPages:int = Math.max(1,Math.ceil(this._mineAccept.length / MINE_PAGE_SIZE));
         var row:Sprite = null;
         while(this._minePublishContent.numChildren > 0)
         {
            this._minePublishContent.removeChildAt(0);
         }
         while(this._mineAcceptContent.numChildren > 0)
         {
            this._mineAcceptContent.removeChildAt(0);
         }
         this._selectedMineRow = null;
         this._mineRowDataMap = new Dictionary(true);
         this._minePublishPageTf.text = this._minePublishPage + 1 + "/" + publishPages;
         this._minePublishPrevBtn.enabled = this._minePublishPage > 0;
         this._minePublishNextBtn.enabled = this._minePublishPage + 1 < publishPages;
         this._mineAcceptPageTf.text = this._mineAcceptPage + 1 + "/" + acceptPages;
         this._mineAcceptPrevBtn.enabled = this._mineAcceptPage > 0;
         this._mineAcceptNextBtn.enabled = this._mineAcceptPage + 1 < acceptPages;
         start = this._minePublishPage * MINE_PAGE_SIZE;
         i = 0;
         while(start + i < this._minePublish.length && i < MINE_PAGE_SIZE)
         {
            row = this.buildListRow(this._minePublish[start + i],i,true,true);
            row.removeEventListener(MouseEvent.CLICK,this.onListRowClick);
            row.addEventListener(MouseEvent.CLICK,this.onMineRowClick,false,0,true);
            row.y = i * MINE_ROW_H;
            this._minePublishContent.addChild(row);
            i++;
         }
         start = this._mineAcceptPage * MINE_PAGE_SIZE;
         i = 0;
         while(start + i < this._mineAccept.length && i < MINE_PAGE_SIZE)
         {
            row = this.buildListRow(this._mineAccept[start + i],i,false,true);
            row.removeEventListener(MouseEvent.CLICK,this.onListRowClick);
            row.addEventListener(MouseEvent.CLICK,this.onMineRowClick,false,0,true);
            row.y = i * MINE_ROW_H;
            this._mineAcceptContent.addChild(row);
            i++;
         }
      }
      
      private function onMineRowClick(param1:MouseEvent) : void
      {
         var info:Object = this._mineRowDataMap[param1.currentTarget];
         if(!info)
         {
            return;
         }
         this.setRowSelected(this._selectedMineRow,false);
         this._selectedMineRow = param1.currentTarget as Sprite;
         this.setRowSelected(this._selectedMineRow,true);
         this.showMineDetail(info.bountyData,Boolean(info.isPublish));
      }
      
      private function showMineDetail(param1:Object, param2:Boolean) : void
      {
         var canReturnExpired:Boolean = false;
         var canReturnDeposit:Boolean = false;
         var canClaimReward:Boolean = false;
         this._mineSelected = param1;
         this._mineIsPublish = param2;
         if(!param1)
         {
            this.clearDetailPane(this._mineDetailContent,"选择一条查看详情");
            this.clearHolder(this._mineRewardHolder);
            return;
         }
         this.fillDetailFields(this._mineDetailContent,param1,param2 ? "【我发布的悬赏】" : "【我接取的悬赏】");
         this.renderRewardIcons(this._mineRewardHolder,param1.items);
         this._mineCancelBtn.enabled = param2 && int(param1.status) == 1 && int(param1.acceptCount) <= 0;
         this._mineAbortBtn.enabled = !param2 && int(param1.myAcceptStatus) == 1 && int(param1.status) == 1;
         canReturnExpired = param2 && int(param1.status) == 4 && !param1.claimed;
         canReturnDeposit = param2 && int(param1.status) == 2 && !param1.publisherDepositSettled;
         canClaimReward = !param2 && int(param1.status) == 2 && int(param1.winnerId) == this.myCharId() && !param1.claimed;
         this._mineClaimBtn.enabled = canReturnExpired || canReturnDeposit || canClaimReward;
         if(canReturnExpired)
         {
            this._mineClaimBtn.text = "返还悬赏奖励";
         }
         else if(canReturnDeposit)
         {
            this._mineClaimBtn.text = "返还发布保证金";
         }
         else
         {
            this._mineClaimBtn.text = "领取悬赏奖励";
         }
      }
      
      private function onMineCancel(param1:MouseEvent) : void
      {
         if(this._mineSelected && this._mineIsPublish)
         {
            MDialog.showMessageDialog("确定取消发布吗？\n\n发布者主动取消后，只返还悬赏奖励；已缴纳的500元宝发布保证金将被扣除且不退。",stage,this.confirmMineCancel,true,MDialog.OK | MDialog.CANCEL);
         }
      }
      
      private function confirmMineCancel(param1:int) : void
      {
         if(param1 == MDialog.OK && this._mineSelected && this._mineIsPublish)
         {
            API.client.requestBountyCancel(Number(this._mineSelected.bountyId));
         }
      }
      
      private function onMineAbort(param1:MouseEvent) : void
      {
         if(this._mineSelected && !this._mineIsPublish)
         {
            API.client.requestBountyAbort(Number(this._mineSelected.bountyId));
         }
      }
      
      private function onMineClaim(param1:MouseEvent) : void
      {
         if(this._mineSelected)
         {
            API.client.requestBountyClaim(Number(this._mineSelected.bountyId));
         }
      }
      
      private function onMineRefresh(param1:MouseEvent) : void
      {
         API.client.requestBountyMine();
      }
      
      private function onMinePublishPrev(param1:MouseEvent) : void
      {
         if(this._minePublishPage > 0)
         {
            --this._minePublishPage;
            this.renderMine();
         }
      }
      
      private function onMinePublishNext(param1:MouseEvent) : void
      {
         if((this._minePublishPage + 1) * MINE_PAGE_SIZE < this._minePublish.length)
         {
            ++this._minePublishPage;
            this.renderMine();
         }
      }
      
      private function onMineAcceptPrev(param1:MouseEvent) : void
      {
         if(this._mineAcceptPage > 0)
         {
            --this._mineAcceptPage;
            this.renderMine();
         }
      }
      
      private function onMineAcceptNext(param1:MouseEvent) : void
      {
         if((this._mineAcceptPage + 1) * MINE_PAGE_SIZE < this._mineAccept.length)
         {
            ++this._mineAcceptPage;
            this.renderMine();
         }
      }
      
      private function renderRewardIcons(param1:Sprite, param2:Array) : void
      {
         var i:int = 0;
         var cell:SimpleItemCell = null;
         var itemObj:Object = null;
         var itemData:ItemData = null;
         var qty:int = 0;
         this.clearHolder(param1);
         if(!param2)
         {
            return;
         }
         i = 0;
         while(i < param2.length && i < 6)
         {
            itemObj = param2[i];
            cell = new SimpleItemCell(true,false);
            cell.x = i * 46;
            cell.y = 0;
            param1.addChild(cell);
            itemData = null;
            qty = itemObj && int(itemObj.qty) > 0 ? int(itemObj.qty) : 1;
            if(itemObj && itemObj.item)
            {
               try
               {
                  itemData = ItemFactory.IItem2ItemData(itemObj.item);
               }
               catch(e:Error)
               {
                  itemData = null;
               }
            }
            if(!itemData && itemObj)
            {
               itemData = ItemFactory.createSingleItem(int(itemObj.itemId));
            }
            if(itemData)
            {
               itemData.count = qty;
               cell.itemData = itemData;
               this.applyRewardCount(cell,qty);
               if(!itemData.isDatReady)
               {
                  this.bindRewardCountOnReady(itemData,cell,qty);
               }
            }
            i++;
         }
      }
      
      private function applyRewardCount(param1:SimpleItemCell, param2:int) : void
      {
         if(!param1 || !param1.countLabel)
         {
            return;
         }
         param1.countLabel.visible = true;
         param1.countLabel.text = param2 > 1 ? String(param2) : " ";
      }
      
      private function bindRewardCountOnReady(param1:ItemData, param2:SimpleItemCell, param3:int) : void
      {
         var data:ItemData = param1;
         var cell:SimpleItemCell = param2;
         var qty:int = param3;
         var onReady:Function = null;
         if(!data || !cell)
         {
            return;
         }
         onReady = function(param1:Event):void
         {
            data.removeEventListener(ItemData.COMPELTE,onReady);
            applyRewardCount(cell,qty);
         };
         data.addEventListener(ItemData.COMPELTE,onReady,false,0,true);
      }
      
      private function clearHolder(param1:Sprite) : void
      {
         if(!param1)
         {
            return;
         }
         while(param1.numChildren > 0)
         {
            param1.removeChildAt(0);
         }
      }
      
      private function formatReward(param1:Object) : String
      {
         var parts:Array = [];
         if(param1.gold > 0)
         {
            parts.push("金币" + param1.gold);
         }
         if(param1.yb > 0)
         {
            parts.push("元宝" + param1.yb);
         }
         if(param1.items && param1.items.length > 0)
         {
            parts.push("道具×" + param1.items.length);
         }
         return parts.length > 0 ? parts.join(" + ") : "无";
      }
      
      private function formatStatus(param1:Object) : String
      {
         switch(int(param1.status))
         {
            case 1:
               if(int(param1.acceptCount) > 0)
               {
                  return "已被接取";
               }
               return "悬赏进行中";
            case 2:
               return param1.claimed ? "已完成(已领)" : "已完成(待领)";
            case 3:
               return "已取消";
            case 4:
               if(int(param1.publisherId) == this.myCharId() && !param1.claimed)
               {
                  return "已过期(待返还)";
               }
               return "已过期";
            default:
               return "未知";
         }
      }
      
      private function statusColorOf(param1:Object) : uint
      {
         if(int(param1.status) == 1 && int(param1.acceptCount) <= 0)
         {
            return STATUS_OK;
         }
         return TEXT;
      }
      
      private function formatAcceptState(param1:Object) : String
      {
         var viewerId:int = this.myCharId();
         if(viewerId > 0 && int(param1.publisherId) == viewerId)
         {
            if(int(param1.acceptCount) > 0)
            {
               return "已被他人接取";
            }
            return int(param1.status) == 1 ? "等待他人接取" : "不可接取";
         }
         if(viewerId > 0 && int(param1.targetId) == viewerId)
         {
            if(int(param1.acceptCount) > 0)
            {
               return "已被他人接取";
            }
            return "不可接取（目标本人）";
         }
         if(int(param1.myAcceptStatus) == 1)
         {
            return "我已接取";
         }
         if(int(param1.myAcceptStatus) == 2)
         {
            return "我已完成";
         }
         if(int(param1.acceptCount) > 0)
         {
            return "已被他人接取";
         }
         if(int(param1.status) != 1)
         {
            return "不可接取";
         }
         return "可接取";
      }
      
      private function formatExpire(param1:Number) : String
      {
         var now:Number = new Date().time / 1000;
         var left:Number = param1 - now;
         if(left <= 0)
         {
            return "已到期";
         }
         if(left < 60)
         {
            return "剩余时间 " + Math.max(1,int(left)) + "秒";
         }
         if(left < 3600)
         {
            return "剩余时间 " + int(left / 60) + "分钟";
         }
         if(left < 86400)
         {
            return "剩余时间 " + int(left / 3600) + "小时";
         }
         return "剩余时间 " + int(left / 86400) + "天";
      }
      
      private function findListItem(param1:Number) : Object
      {
         var i:int = 0;
         i = 0;
         while(i < this._listItems.length)
         {
            if(Number(this._listItems[i].bountyId) == param1)
            {
               return this._listItems[i];
            }
            i++;
         }
         return null;
      }
      
      private function findMineItem(param1:Number) : Object
      {
         var i:int = 0;
         i = 0;
         while(i < this._minePublish.length)
         {
            if(Number(this._minePublish[i].bountyId) == param1)
            {
               return this._minePublish[i];
            }
            i++;
         }
         i = 0;
         while(i < this._mineAccept.length)
         {
            if(Number(this._mineAccept[i].bountyId) == param1)
            {
               return this._mineAccept[i];
            }
            i++;
         }
         return null;
      }
      
      private function myCharId() : int
      {
         try
         {
            if(API.dataCenter && API.dataCenter.stats)
            {
               return int(API.dataCenter.stats.id);
            }
         }
         catch(e:Error)
         {
         }
         return 0;
      }
      
      private function makeStyledInput(param1:Number, param2:Number, param3:Number, param4:Number, param5:int = 16) : MTextInput2
      {
         var input:MTextInput2 = new MTextInput2();
         input.enableInput = true;
         input.maxChars = param5;
         input.setSize(param3,param4);
         input.align = "left";
         input.x = param1;
         input.y = param2;
         return input;
      }
      
      private function readInputText(param1:MTextInput2) : String
      {
         var t:String = "";
         if(!param1)
         {
            return "";
         }
         try
         {
            t = param1.text ? param1.text : "";
         }
         catch(e1:Error)
         {
            t = "";
         }
         if((!t || t.length == 0) && param1.textField)
         {
            t = param1.textField.text ? param1.textField.text : "";
         }
         return t;
      }
      
      private function jobNameOf(param1:*) : String
      {
         var name:String = "";
         try
         {
            name = JobTool.getJobName(int(param1));
         }
         catch(e:Error)
         {
            name = "";
         }
         if(!name || name.length == 0)
         {
            return "未知";
         }
         return name;
      }
      
      private function makeInput(param1:Number, param2:Number, param3:Number, param4:Number) : TextField
      {
         var bg:Shape = null;
         var tf:TextField = null;
         var fmt:TextFormat = null;
         bg = new Shape();
         bg.graphics.beginFill(921102,0.9);
         bg.graphics.lineStyle(1,6710886);
         bg.graphics.drawRoundRect(0,0,param3,param4,4,4);
         bg.graphics.endFill();
         bg.x = param1;
         bg.y = param2;
         tf = new TextField();
         fmt = new TextFormat("SimSun",12,16777215);
         fmt.align = TextFormatAlign.LEFT;
         tf.defaultTextFormat = fmt;
         tf.type = TextFieldType.INPUT;
         tf.selectable = true;
         tf.border = false;
         tf.background = true;
         tf.backgroundColor = 921102;
         tf.width = param3;
         tf.height = param4;
         tf.x = param1;
         tf.y = param2;
         tf.text = "";
         return tf;
      }
      
      private function card(param1:Number, param2:Number, param3:Number, param4:Number, param5:uint, param6:Number, param7:uint, param8:Number) : Sprite
      {
         var s:Sprite = new Sprite();
         s.graphics.beginFill(param5,param6);
         s.graphics.lineStyle(1,param7,param8);
         s.graphics.drawRoundRect(0,0,param3,param4,8,8);
         s.graphics.endFill();
         s.x = param1;
         s.y = param2;
         return s;
      }
      
      private function circle(param1:Number, param2:Number, param3:Number, param4:uint) : Sprite
      {
         var s:Sprite = new Sprite();
         s.graphics.beginFill(param4,1);
         s.graphics.drawCircle(param1,param2,param3);
         s.graphics.endFill();
         return s;
      }
      
      private function tf(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number, param8:String = "left") : TextField
      {
         var field:TextField = new TextField();
         var format:TextFormat = new TextFormat("SimSun",param2,param3,param4);
         format.align = param8;
         field.defaultTextFormat = format;
         field.setTextFormat(format);
         field.text = param1 ? param1 : "";
         field.x = param5;
         field.y = param6;
         field.width = param7;
         field.height = param2 + 8;
         field.selectable = false;
         field.mouseEnabled = false;
         field.autoSize = TextFieldAutoSize.NONE;
         field.filters = [new GlowFilter(0,0.8,2,2,4)];
         return field;
      }
   }
}

