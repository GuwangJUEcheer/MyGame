package com.mxw.uifl.controls.auction
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.auction.AuctionLotInfo;
   import com.mxw.game.ui.UI;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.utils.Timer;
   
   public class AuctionWindow extends UIWindow
   {
      
      private static const FORCE_DEBUG_LOTS:Boolean = false;
      
      private static const MIN_PUBLIC_ROWS:int = 7;
      
      private static const MIN_MANAGE_ROWS:int = 4;
      
      private static const DEBUG_ITEM_IDS:Array = [13200000,13200001,13200002,13200003,13200004,13200005,13200006,13200007,13200008,13200009];
      
      private static const DEBUG_ITEM_COUNTS:Array = [1,1,1,1,1,1,1,1,1,1];
      
      private static const BID_DURATION_OPTIONS:Array = [10,20,30,40,50,60];
      
      private var _publicPanel:DisplayObject;
      
      private var _sellerPanel:DisplayObject;
      
      private var _managePanel:DisplayObject;
      
      private var _publicTitle:MLabel;
      
      private var _sellerTitle:MLabel;
      
      private var _manageTitle:MLabel;
      
      private var _publicHeader1:MLabel;
      
      private var _publicHeader2:MLabel;
      
      private var _publicHeader3:MLabel;
      
      private var _publicHeader4:MLabel;
      
      private var _manageHeader1:MLabel;
      
      private var _manageHeader2:MLabel;
      
      private var _manageHeader3:MLabel;
      
      private var _manageHeader4:MLabel;
      
      private var _publicList:ScrollPane;
      
      private var _manageList:ScrollPane;
      
      private var _sellerCell:SimpleItemCell;
      
      private var _sellerHint:MLabel;
      
      private var _sellerPriceLabel:MLabel;
      
      private var _sellerTimeLabel:MLabel;
      
      private var _sellerUsageTitle:MLabel;
      
      private var _sellerUsageBody1:MLabel;
      
      private var _sellerUsageBody2:MLabel;
      
      private var _sellerNoticeTitle:MLabel;
      
      private var _sellerNoticeBody1:MLabel;
      
      private var _sellerNoticeBody2:MLabel;
      
      private var _sellerPriceInput:MTextInput2;
      
      private var _sellerCountInput:MTextInput2;
      
      private var _sellerTimeInput:MTextInput2;
      
      private var _sellerBidDurationBox:MComboBox;
      
      private var _sellerUpBtn:MButton3;
      
      private var _bottomCloseBtn:MButton3;
      
      private var _selectedItem:ItemData;
      
      private var _pendingCancelLotId:int = 0;
      
      private var _publicLots:Array = [];
      
      private var _manageLots:Array = [];
      
      private var _publicRows:Array = [];
      
      private var _publicContainer:Sprite;
      
      private var _manageContainer:Sprite;
      
      private var _timer:Timer;
      
      private var _pendingListInfo:Object;
      
      public function AuctionWindow()
      {
         super(820,500,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "火影世界 - 全服竞拍";
         this.buildPanels();
         this.buildLeftList();
         this.buildSellerPanel();
         this.buildManageList();
         this.buildBottomCloseButton();
         this._timer = new Timer(1000);
         this._timer.addEventListener(TimerEvent.TIMER,this.timerHandler,false,0,true);
         addEventListener(Event.ADDED_TO_STAGE,this.addStageHandler,false,0,true);
         addEventListener(Event.REMOVED_FROM_STAGE,this.removeStageHandler,false,0,true);
      }
      
      private function buildPanels() : void
      {
         var _loc1_:Number = this._contentBg.x + 2;
         var _loc2_:Number = this._contentBg.y + 2;
         var _loc3_:Number = 347;
         var _loc4_:Number = this._contentBg.height - 4;
         var _loc5_:Number = _loc1_ + _loc3_ + 6;
         var _loc6_:Number = this._contentBg.width - (_loc5_ - this._contentBg.x) - 2;
         var _loc7_:Number = 190;
         var _loc8_:Number = _loc4_ - _loc7_ - 6;
         this._publicPanel = this.drawPanel(_loc1_,_loc2_,_loc3_,_loc4_);
         this._sellerPanel = this.drawPanel(_loc5_,_loc2_,_loc6_,_loc7_);
         this._managePanel = this.drawPanel(_loc5_,_loc2_ + _loc7_ + 6,_loc6_,_loc8_);
         addChild(this._publicPanel);
         addChild(this._sellerPanel);
         addChild(this._managePanel);
         this._publicTitle = this.makeLabel("即将开始竞拍的道具",_loc1_ + 8,_loc2_ + 4,UIConfig.UI_ORANGE,_loc3_ - 16,"center",13);
         this._sellerTitle = this.makeLabel("注册上架竞拍商品",_loc5_ + 8,_loc2_ + 4,UIConfig.UI_ORANGE,_loc6_ - 16,"center",13);
         this._manageTitle = this.makeLabel("竞拍商品管理",_loc5_ + 8,_loc2_ + _loc7_ + 10,UIConfig.UI_ORANGE,_loc6_ - 16,"center",13);
         addChild(this._publicTitle);
         addChild(this._sellerTitle);
         addChild(this._manageTitle);
         this._publicHeader1 = this.makeLabel("编号",_loc1_ + 4,_loc2_ + 26,UIConfig.UI_WHITE,32,"center");
         this._publicHeader2 = this.makeLabel("道具详情",_loc1_ + 36,_loc2_ + 26,UIConfig.UI_WHITE,150,"center");
         this._publicHeader3 = this.makeLabel("竞拍时间",_loc1_ + 186,_loc2_ + 26,UIConfig.UI_WHITE,64,"center");
         this._publicHeader4 = this.makeLabel("状态",_loc1_ + 250,_loc2_ + 26,UIConfig.UI_WHITE,58,"center");
         addChild(this._publicHeader1);
         addChild(this._publicHeader2);
         addChild(this._publicHeader3);
         addChild(this._publicHeader4);
         this._manageHeader1 = this.makeLabel("编号",_loc5_ + 4,_loc2_ + _loc7_ + 34,UIConfig.UI_WHITE,32,"center");
         this._manageHeader2 = this.makeLabel("道具详情",_loc5_ + 36,_loc2_ + _loc7_ + 34,UIConfig.UI_WHITE,_loc6_ - 222,"center");
         this._manageHeader3 = this.makeLabel("状态",_loc5_ + _loc6_ - 186,_loc2_ + _loc7_ + 34,UIConfig.UI_WHITE,76,"center");
         this._manageHeader4 = this.makeLabel("管理",_loc5_ + _loc6_ - 110,_loc2_ + _loc7_ + 34,UIConfig.UI_WHITE,78,"center");
         addChild(this._manageHeader1);
         addChild(this._manageHeader2);
         addChild(this._manageHeader3);
         addChild(this._manageHeader4);
      }
      
      private function buildLeftList() : void
      {
         var _loc1_:Number = this._publicPanel.x + 4;
         var _loc2_:Number = this._publicPanel.y + 44;
         this._publicContainer = new Sprite();
         this._publicList = new ScrollPane();
         this._publicList.x = _loc1_;
         this._publicList.y = _loc2_;
         this._publicList.width = 331;
         this._publicList.height = this._publicPanel.height - 50;
         this._publicList.horizontalScrollPolicy = ScrollPolicy.OFF;
         this._publicList.verticalScrollPolicy = ScrollPolicy.AUTO;
         this._publicList.verticalLineScrollSize = 18;
         this._publicList.source = this._publicContainer;
         addChild(this._publicList);
      }
      
      private function buildSellerPanel() : void
      {
         var _loc1_:Number = this._sellerPanel.x;
         var _loc2_:Number = this._sellerPanel.y;
         this._sellerCell = new SimpleItemCell();
         this._sellerCell.x = _loc1_ + 14;
         this._sellerCell.y = _loc2_ + 30;
         this._sellerCell.dropItemFun = this.dropItemHandler;
         addChild(this._sellerCell);
         this._sellerHint = this.makeLabel("请上架物品",_loc1_ + 74,_loc2_ + 32,UIConfig.UI_WHITE,126,"left",12);
         addChild(this._sellerHint);
         this._sellerPriceLabel = this.makeLabel("上架数量",_loc1_ + 74,this._sellerCell.y + 25,UIConfig.UI_WHITE,58,"left",12);
         this._sellerTimeLabel = this.makeLabel("起拍价",_loc1_ + 196,this._sellerCell.y + 25,UIConfig.UI_WHITE,46,"left",12);
         addChild(this._sellerPriceLabel);
         addChild(this._sellerTimeLabel);
         this._sellerCountInput = this.makeInput(_loc1_ + 126,this._sellerCell.y + 25,60);
         this._sellerCountInput.text = "1";
         this._sellerPriceInput = this.makeInput(_loc1_ + 238,this._sellerCell.y + 25,124);
         this._sellerTimeInput = this.makeInput(_loc1_ + 196,_loc2_ + 31,26);
         this._sellerTimeInput.text = "1";
         addChild(this._sellerCountInput);
         addChild(this._sellerPriceInput);
         addChild(this._sellerTimeInput);
         addChild(this.makeLabel("公示时间",_loc1_ + 140,_loc2_ + 32,UIConfig.UI_WHITE,54,"left",12));
         addChild(this.makeLabel("分钟",_loc1_ + 224,_loc2_ + 32,UIConfig.UI_WHITE,28,"left",12));
         addChild(this.makeLabel("竞拍时间",_loc1_ + 258,_loc2_ + 32,UIConfig.UI_WHITE,54,"left",12));
         this._sellerBidDurationBox = new MComboBox();
         this._sellerBidDurationBox.width = 48;
         this._sellerBidDurationBox.height = 20;
         this._sellerBidDurationBox.x = _loc1_ + 314;
         this._sellerBidDurationBox.y = _loc2_ + 31;
         this._sellerBidDurationBox.dataProvider = new DataProvider(BID_DURATION_OPTIONS);
         this._sellerBidDurationBox.selectedIndex = 0;
         addChild(this._sellerBidDurationBox);
         addChild(this.makeLabel("秒",_loc1_ + 366,_loc2_ + 32,UIConfig.UI_WHITE,16,"left",12));
         this._sellerUpBtn = this.makeButton("上架",_loc1_ + (this._sellerPanel.width - 108) / 2,_loc2_ + 78,108,this.upShelfHandler);
         addChild(this._sellerUpBtn);
         this._sellerUsageTitle = this.makeLabel("使用说明",_loc1_ + 16,_loc2_ + 112,UIConfig.UI_GREEN,80,"left",12);
         this._sellerUsageBody1 = this.makeLabel("1. 玩家上架可交易道具",_loc1_ + 82,_loc2_ + 112,UIConfig.UI_WHITE,340,"left",12);
         this._sellerUsageBody2 = this.makeLabel("2. 上架需支付500元宝保证金，公示期下架或流拍后可取回保证金",_loc1_ + 82,_loc2_ + 130,UIConfig.UI_WHITE,340,"left",12);
         this._sellerNoticeTitle = this.makeLabel("注意事项",_loc1_ + 16,_loc2_ + 150,16733525,80,"left",12);
         this._sellerNoticeBody1 = this.makeLabel("1. 设置起拍价、公示时间和竞拍时间后点击上架",_loc1_ + 82,_loc2_ + 150,UIConfig.UI_WHITE,340,"left",12);
         this._sellerNoticeBody2 = this.makeLabel("2. 进入竞拍后反悔，需承担违约责任(违约金2000元宝)",_loc1_ + 82,_loc2_ + 168,UIConfig.UI_WHITE,340,"left",12);
         addChild(this._sellerUsageTitle);
         addChild(this._sellerUsageBody1);
         addChild(this._sellerUsageBody2);
         addChild(this._sellerNoticeTitle);
         addChild(this._sellerNoticeBody1);
         addChild(this._sellerNoticeBody2);
      }
      
      private function buildManageList() : void
      {
         var _loc1_:Number = this._managePanel.x + 4;
         var _loc2_:Number = this._managePanel.y + 54;
         this._manageContainer = new Sprite();
         this._manageList = new ScrollPane();
         this._manageList.x = _loc1_;
         this._manageList.y = _loc2_;
         this._manageList.width = this._managePanel.width - 12;
         this._manageList.height = this._managePanel.height - 58;
         this._manageList.horizontalScrollPolicy = ScrollPolicy.OFF;
         this._manageList.verticalScrollPolicy = ScrollPolicy.AUTO;
         this._manageList.verticalLineScrollSize = 18;
         this._manageList.source = this._manageContainer;
         addChild(this._manageList);
      }
      
      private function buildBottomCloseButton() : void
      {
         this._bottomCloseBtn = this.makeButton("关闭",(this._width - 90) / 2,this._height - 28,90,this.bottomCloseHandler);
         addChild(this._bottomCloseBtn);
      }
      
      private function drawPanel(param1:Number, param2:Number, param3:Number, param4:Number) : Sprite
      {
         var _loc5_:Sprite = new Sprite();
         _loc5_.x = param1;
         _loc5_.y = param2;
         var _loc6_:MYellow_background = new MYellow_background();
         _loc6_.width = param3;
         _loc6_.height = param4;
         _loc5_.addChild(_loc6_);
         var _loc7_:Sprite = new Sprite();
         _loc7_.graphics.lineStyle(1,0,0.55);
         _loc7_.graphics.drawRect(0,0,param3,param4);
         _loc5_.addChild(_loc7_);
         return _loc5_;
      }
      
      private function makeLabel(param1:String, param2:Number, param3:Number, param4:uint, param5:Number = 180, param6:String = "left", param7:Number = 12) : MLabel
      {
         var _loc8_:MLabel = new MGlowLabel();
         _loc8_.text = param1;
         _loc8_.x = param2;
         _loc8_.y = param3;
         _loc8_.color = param4;
         _loc8_.width = param5;
         _loc8_.fontSize = param7;
         _loc8_.align = param6;
         _loc8_.adjustContent = false;
         _loc8_.showTip = false;
         return _loc8_;
      }
      
      private function makeInput(param1:Number, param2:Number, param3:Number) : MTextInput2
      {
         var _loc4_:MTextInput2 = new MTextInput2();
         _loc4_.x = param1;
         _loc4_.y = param2;
         _loc4_.setSize(param3,20);
         _loc4_.enableInput = true;
         _loc4_.restrict = "0-9";
         _loc4_.maxChars = 10;
         _loc4_.align = "center";
         _loc4_.fontSize = 12;
         return _loc4_;
      }
      
      private function makeButton(param1:String, param2:Number, param3:Number, param4:Number, param5:Function) : MButton3
      {
         var _loc6_:MButton3 = new MButtonF();
         _loc6_.text = param1;
         _loc6_.x = param2;
         _loc6_.y = param3;
         _loc6_.width = param4;
         _loc6_.addEventListener(MouseEvent.CLICK,param5,false,0,true);
         return _loc6_;
      }
      
      private function addStageHandler(param1:Event) : void
      {
         if(FORCE_DEBUG_LOTS)
         {
            this.refreshData(null,null,0);
         }
         API.client.requestAuctionOpenPanel();
         this._timer.start();
      }
      
      private function removeStageHandler(param1:Event) : void
      {
         this._timer.stop();
      }
      
      public function refreshData(param1:Array, param2:Array, param3:int) : void
      {
         if(FORCE_DEBUG_LOTS)
         {
            this._publicLots = this.createDebugPublicLots();
            this._manageLots = this.createDebugManageLots();
            AuctionDataManager.getInstance().serverNow = new Date().time / 1000;
         }
         else
         {
            this._publicLots = [];
            if(param1)
            {
               this._publicLots = param1.filter(this.isVisiblePublicLot);
            }
            this._manageLots = param2 ? param2 : [];
         }
         this.renderPublicLots();
         this.renderManageLots();
      }
      
      private function renderPublicLots() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(!this._publicList)
         {
            return;
         }
         this.clearContainer(this._publicContainer);
         this._publicRows = [];
         this._publicContainer.graphics.clear();
         this._publicContainer.graphics.beginFill(0,0);
         _loc2_ = Math.max(MIN_PUBLIC_ROWS,this._publicLots.length);
         this._publicContainer.graphics.drawRect(0,0,308,Math.max(56,_loc2_ * 56));
         this._publicContainer.graphics.endFill();
         _loc1_ = 0;
         while(_loc1_ < _loc2_)
         {
            this._publicRows.push(this.createPublicRow(_loc1_,_loc1_ < this._publicLots.length ? this._publicLots[_loc1_] : null));
            this._publicContainer.addChild(this._publicRows[_loc1_]);
            _loc1_++;
         }
         this._publicList.update();
      }
      
      private function renderManageLots() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(!this._manageList)
         {
            return;
         }
         this.clearContainer(this._manageContainer);
         this._manageContainer.graphics.clear();
         this._manageContainer.graphics.beginFill(0,0);
         _loc2_ = Math.max(MIN_MANAGE_ROWS,this._manageLots.length);
         this._manageContainer.graphics.drawRect(0,0,this._manageList.width - 24,Math.max(56,_loc2_ * 56));
         this._manageContainer.graphics.endFill();
         _loc1_ = 0;
         while(_loc1_ < _loc2_)
         {
            this._manageContainer.addChild(this.createManageRow(_loc1_,_loc1_ < this._manageLots.length ? this._manageLots[_loc1_] : null));
            _loc1_++;
         }
         this._manageList.update();
      }
      
      private function createPublicRow(param1:int, param2:AuctionLotInfo) : Sprite
      {
         var _loc3_:Sprite = new Sprite();
         var _loc4_:SimpleItemCell = null;
         var _loc5_:MLabel = null;
         var _loc6_:DisplayObject = null;
         _loc6_ = new MSelected_background1();
         _loc6_.width = 308;
         _loc6_.height = 55;
         _loc6_.visible = false;
         _loc3_.addChild(_loc6_);
         _loc3_.graphics.lineStyle(1,9133611,1);
         _loc3_.graphics.beginFill(5913364,0.22);
         _loc3_.graphics.drawRect(0,0,308,55);
         _loc3_.graphics.endFill();
         _loc3_.graphics.moveTo(32,0);
         _loc3_.graphics.lineTo(32,56);
         _loc3_.graphics.moveTo(182,0);
         _loc3_.graphics.lineTo(182,56);
         _loc3_.graphics.moveTo(246,0);
         _loc3_.graphics.lineTo(246,56);
         _loc3_.x = 0;
         _loc3_.y = param1 * 56;
         _loc5_ = this.makeLabel(param1 + 1,6,18,UIConfig.UI_WHITE,22,"center");
         _loc3_.addChild(_loc5_);
         _loc4_ = new SimpleItemCell(true,true);
         _loc4_.x = 34;
         _loc4_.y = 8;
         _loc4_.itemData = param2 ? param2.itemData : null;
         _loc4_.countLabel.text = Boolean(param2) && param2.itemCount > 1 ? param2.itemCount : " ";
         _loc3_.addChild(_loc4_);
         _loc5_ = this.makeLabel(param2 ? param2.itemName : "--",80,18,UIConfig.UI_ORANGE,100,"left");
         _loc3_.addChild(_loc5_);
         _loc5_ = this.makeLabel(this.getAuctionTimeText(param2),184,18,UIConfig.UI_WHITE,60,"center");
         _loc3_.addChild(_loc5_);
         _loc5_ = this.makeLabel(this.getPublicStateText(param2),248,18,this.getPublicStateColor(param2),54,"center");
         _loc3_.addChild(_loc5_);
         _loc5_ = this.makeLabel("单击左键开始竞拍",80,4,UIConfig.UI_GREEN,150,"left",11);
         _loc5_.visible = false;
         _loc3_.addChild(_loc5_);
         _loc3_.addEventListener(MouseEvent.ROLL_OVER,this.rowOverHandler,false,0,true);
         _loc3_.addEventListener(MouseEvent.ROLL_OUT,this.rowOutHandler,false,0,true);
         _loc3_.addEventListener(MouseEvent.MOUSE_DOWN,this.publicRowClickHandler,false,0,true);
         _loc3_.addEventListener(MouseEvent.CLICK,this.publicRowClickHandler,false,0,true);
         _loc3_.name = param2 ? "lot" : "empty";
         _loc3_.mouseChildren = false;
         _loc3_.buttonMode = param2 != null;
         _loc3_.useHandCursor = param2 != null;
         return _loc3_;
      }
      
      private function createManageRow(param1:int, param2:AuctionLotInfo) : Sprite
      {
         var _loc3_:Sprite = new Sprite();
         var _loc4_:SimpleItemCell = null;
         var _loc5_:MLabel = null;
         var _loc6_:MButton3 = null;
         var _loc7_:String = null;
         var _loc8_:Number = this._manageList.width - 24;
         var _loc9_:Number = _loc8_ - 154;
         var _loc10_:Number = _loc8_ - 78;
         _loc3_.graphics.lineStyle(1,9133611,1);
         _loc3_.graphics.beginFill(5913364,0.22);
         _loc3_.graphics.drawRect(0,0,_loc8_,55);
         _loc3_.graphics.endFill();
         _loc3_.graphics.moveTo(32,0);
         _loc3_.graphics.lineTo(32,56);
         _loc3_.graphics.moveTo(_loc9_,0);
         _loc3_.graphics.lineTo(_loc9_,56);
         _loc3_.graphics.moveTo(_loc10_,0);
         _loc3_.graphics.lineTo(_loc10_,56);
         _loc3_.x = 0;
         _loc3_.y = param1 * 56;
         _loc5_ = this.makeLabel(param1 + 1,6,18,UIConfig.UI_WHITE,22,"center");
         _loc3_.addChild(_loc5_);
         _loc4_ = new SimpleItemCell(true,true);
         _loc4_.x = 34;
         _loc4_.y = 8;
         _loc4_.itemData = param2 ? param2.itemData : null;
         _loc4_.countLabel.text = Boolean(param2) && param2.itemCount > 1 ? param2.itemCount : " ";
         _loc3_.addChild(_loc4_);
         _loc5_ = this.makeLabel(param2 ? param2.itemName : "--",82,18,UIConfig.UI_ORANGE,_loc9_ - 90,"left");
         _loc3_.addChild(_loc5_);
         _loc5_ = this.makeLabel(param2 ? this.getManageStateText(param2) : "--",_loc9_,18,UIConfig.UI_WHITE,_loc10_ - _loc9_,"center");
         _loc3_.addChild(_loc5_);
         _loc7_ = this.getManageActionText(param2);
         if(_loc7_ != "")
         {
            _loc6_ = this.makeButton(_loc7_,_loc10_ + (_loc8_ - _loc10_ - 54) / 2,16,54,this.manageActionHandler);
            _loc6_["lot"] = param2;
            _loc3_.addChild(_loc6_);
         }
         return _loc3_;
      }
      
      private function createDebugPublicLots() : Array
      {
         return this.createDebugLots(false);
      }
      
      private function createDebugManageLots() : Array
      {
         return this.createDebugLots(true);
      }
      
      private function createDebugLots(param1:Boolean) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:int = int(new Date().time / 1000);
         var _loc4_:int = API.dataCenter.stats ? int(API.dataCenter.stats.id) : 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc11_:int = 0;
         while(_loc5_ < 20)
         {
            _loc6_ = int(_loc5_ % DEBUG_ITEM_IDS.length);
            _loc7_ = int(DEBUG_ITEM_IDS[_loc6_]);
            if(param1)
            {
               if(_loc5_ % 3 == 0)
               {
                  _loc8_ = 0;
               }
               else if(_loc5_ % 3 == 1)
               {
                  _loc8_ = 2;
               }
               else
               {
                  _loc8_ = 3;
               }
               _loc9_ = _loc4_;
               _loc11_ = _loc8_ == 2 ? _loc4_ : 0;
            }
            else
            {
               _loc8_ = _loc5_ % 2 == 0 ? 0 : 1;
               _loc9_ = 30000 + _loc5_;
               _loc11_ = 0;
            }
            _loc2_.push(this.createDebugLot({
               "lotId":(param1 ? 9100 : 9000) + _loc5_ + 1,
               "itemId":_loc7_,
               "count":int(DEBUG_ITEM_COUNTS[_loc6_]),
               "state":_loc8_,
               "sellerId":_loc9_,
               "sellerName":(param1 ? "我" : "系统" + (_loc5_ + 1)),
               "highestBidderId":_loc11_,
               "highestBidderName":(_loc11_ > 0 ? "我" : ""),
               "minBid":100 + _loc5_ * 10,
               "currentBid":(_loc8_ == 1 || _loc8_ == 2 ? 150 + _loc5_ * 12 : 0),
               "increment":10 + _loc6_ * 5,
               "previewDuration":1800 + _loc6_ * 600,
               "bidDuration":10 + _loc5_ % 6 * 10,
               "previewEndAt":(_loc8_ == 0 ? _loc3_ + 180 + _loc5_ * 25 : _loc3_ - 60),
               "bidEndAt":(_loc8_ == 1 ? _loc3_ + 900 + _loc5_ * 20 : _loc3_ - 30)
            }));
            _loc5_++;
         }
         return _loc2_;
      }
      
      private function createDebugLot(param1:Object) : AuctionLotInfo
      {
         var _loc2_:AuctionLotInfo = new AuctionLotInfo();
         var _loc3_:ItemData = ItemFactory.createSingleItem(int(param1.itemId));
         _loc2_.lotId = int(param1.lotId);
         _loc2_.state = int(param1.state);
         _loc2_.sellerId = int(param1.sellerId);
         _loc2_.sellerName = param1.sellerName;
         _loc2_.highestBidderId = param1.hasOwnProperty("highestBidderId") ? int(param1.highestBidderId) : 0;
         _loc2_.highestBidderName = param1.hasOwnProperty("highestBidderName") ? param1.highestBidderName : "";
         _loc2_.minBid = int(param1.minBid);
         _loc2_.currentBid = int(param1.currentBid);
         _loc2_.increment = int(param1.increment);
         _loc2_.previewDuration = int(param1.previewDuration);
         _loc2_.bidDuration = param1.hasOwnProperty("bidDuration") ? int(param1.bidDuration) : 10;
         _loc2_.previewEndAt = int(param1.previewEndAt);
         _loc2_.bidEndAt = int(param1.bidEndAt);
         _loc2_.itemData = _loc3_;
         if(_loc2_.itemData)
         {
            _loc2_.itemData.count = param1.hasOwnProperty("count") ? int(param1.count) : 1;
            _loc2_.itemData.canTrade = true;
         }
         _loc2_.itemName = param1.hasOwnProperty("itemName") ? param1.itemName : (_loc2_.itemData ? _loc2_.itemData.name : "");
         _loc2_.itemCount = param1.hasOwnProperty("count") ? int(param1.count) : 1;
         return _loc2_;
      }
      
      private function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         var live:ItemData = null;
         var bagSlot:int = 0;
         if(param1 == null)
         {
            this._selectedItem = null;
            this._sellerCell.itemData = null;
            return;
         }
         if(!param1.canTrade)
         {
            API.ui.addNotice("绑定道具不可上架竞拍");
            return;
         }
         bagSlot = param1.position;
         if(bagSlot <= 0)
         {
            API.ui.addNotice("只能上架背包中的道具");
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
            API.ui.addNotice("绑定道具不可上架竞拍");
            return;
         }
         if(param1.itemId > 0 && live.itemId > 0 && param1.itemId != live.itemId)
         {
            API.ui.addNotice("背包道具已变化，请重新拖入");
            return;
         }
         this._selectedItem = live;
         this._sellerCell.itemData = live;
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
      
      private function readLiveQty(param1:ItemData) : int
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
      
      private function upShelfHandler(param1:MouseEvent) : void
      {
         var _loc2_:int = int(this._sellerCountInput.text);
         var _loc3_:int = int(this._sellerPriceInput.text);
         var _loc4_:int = int(this._sellerTimeInput.text);
         var _loc5_:int = 10;
         var bagSlot:int = 0;
         var live:ItemData = null;
         var liveQty:int = 0;
         if(this._selectedItem == null)
         {
            API.ui.addNotice("请先拖入要竞拍的商品");
            return;
         }
         bagSlot = this._selectedItem.position;
         live = this.getLiveBagItem(bagSlot);
         if(!live || !live.canTrade)
         {
            API.ui.addNotice("道具已不在背包或已绑定，请重新拖入");
            this._selectedItem = null;
            this._sellerCell.itemData = null;
            return;
         }
         if(this._selectedItem.itemId > 0 && live.itemId > 0 && this._selectedItem.itemId != live.itemId)
         {
            API.ui.addNotice("背包道具已变化，请重新拖入");
            this._selectedItem = null;
            this._sellerCell.itemData = null;
            return;
         }
         this._selectedItem = live;
         this._sellerCell.itemData = live;
         liveQty = this.readLiveQty(live);
         if(_loc2_ <= 0)
         {
            API.ui.addNotice("请输入上架数量");
            return;
         }
         if(liveQty <= 0)
         {
            API.ui.addNotice("道具数量无效");
            return;
         }
         if(_loc2_ > liveQty)
         {
            API.ui.addNotice("上架数量不能大于背包实时数量（当前" + liveQty + "）");
            return;
         }
         if(_loc3_ <= 0)
         {
            API.ui.addNotice("请输入起拍价");
            return;
         }
         if(_loc4_ <= 0)
         {
            API.ui.addNotice("请输入公示分钟数");
            return;
         }
         if(this._sellerBidDurationBox && this._sellerBidDurationBox.selectedIndex >= 0 && this._sellerBidDurationBox.selectedIndex < BID_DURATION_OPTIONS.length)
         {
            _loc5_ = int(BID_DURATION_OPTIONS[this._sellerBidDurationBox.selectedIndex]);
         }
         this._pendingListInfo = {
            "position":bagSlot,
            "itemId":(live.itemId > 0 ? live.itemId : live.id),
            "count":_loc2_,
            "minBid":_loc3_,
            "previewSeconds":_loc4_ * 60,
            "bidDuration":_loc5_
         };
         MDialog.showMessageDialog("上架竞拍需要支付500元宝保证金；公示期主动下架或流拍后可在竞拍窗口取回道具与全部保证金。是否确认上架？",stage,this.confirmAuctionListItem,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function confirmAuctionListItem(param1:int) : void
      {
         var live:ItemData = null;
         var liveQty:int = 0;
         var bagSlot:int = 0;
         var qty:int = 0;
         if(param1 == MDialog.OK && this._pendingListInfo)
         {
            bagSlot = int(this._pendingListInfo.position);
            qty = int(this._pendingListInfo.count);
            live = this.getLiveBagItem(bagSlot);
            if(!live || !live.canTrade)
            {
               API.ui.addNotice("道具已不在背包，上架已取消");
               this._pendingListInfo = null;
               this._selectedItem = null;
               this._sellerCell.itemData = null;
               return;
            }
            if(int(this._pendingListInfo.itemId) > 0 && live.itemId > 0 && int(this._pendingListInfo.itemId) != live.itemId)
            {
               API.ui.addNotice("道具已变化，请重新拖入后上架");
               this._pendingListInfo = null;
               this._selectedItem = null;
               this._sellerCell.itemData = null;
               return;
            }
            liveQty = this.readLiveQty(live);
            if(qty <= 0 || qty > liveQty)
            {
               API.ui.addNotice("道具数量已变化（可能已拆分），请重新上架");
               this._pendingListInfo = null;
               return;
            }
            API.client.requestAuctionListItem(bagSlot,qty,this._pendingListInfo.minBid,this._pendingListInfo.previewSeconds,this._pendingListInfo.bidDuration);
            this._selectedItem = null;
            this._sellerCell.itemData = null;
         }
         this._pendingListInfo = null;
      }
      
      private function manageActionHandler(param1:MouseEvent) : void
      {
         var _loc2_:AuctionLotInfo = param1.currentTarget["lot"] as AuctionLotInfo;
         var _loc3_:int = 0;
         if(!_loc2_)
         {
            return;
         }
         _loc3_ = AuctionDataManager.getInstance().getEffectiveState(_loc2_);
         if(_loc3_ == 0 && _loc2_.sellerId == API.dataCenter.stats.id)
         {
            API.client.requestAuctionCancel(_loc2_.lotId);
            AuctionDataManager.getInstance().removeLotLocally(_loc2_.lotId);
         }
         else if(_loc3_ == 1 && _loc2_.sellerId == API.dataCenter.stats.id)
         {
            MDialog.showMessageDialog("该道具已经进入竞拍阶段，反悔取消将产生2000元宝违约金，确定继续取消吗？",stage,this.confirmCancelBidLot,true,MDialog.OK | MDialog.CANCEL);
            this._pendingCancelLotId = _loc2_.lotId;
         }
         else if(_loc3_ == 2 && _loc2_.highestBidderId == API.dataCenter.stats.id)
         {
            API.client.requestAuctionClaim(_loc2_.lotId);
         }
         else if(_loc3_ == 3 && _loc2_.sellerId == API.dataCenter.stats.id)
         {
            API.client.requestAuctionClaim(_loc2_.lotId);
         }
         else if(_loc3_ == 4 && _loc2_.sellerId == API.dataCenter.stats.id)
         {
            API.client.requestAuctionClaim(_loc2_.lotId);
         }
      }
      
      private function confirmCancelBidLot(param1:int) : void
      {
         if(param1 == MDialog.OK && this._pendingCancelLotId > 0)
         {
            API.client.requestAuctionCancel(this._pendingCancelLotId);
            AuctionDataManager.getInstance().removeLotLocally(this._pendingCancelLotId);
         }
         this._pendingCancelLotId = 0;
      }
      
      private function getManageActionText(param1:AuctionLotInfo) : String
      {
         var _loc2_:int = 0;
         if(!param1)
         {
            return "";
         }
         _loc2_ = AuctionDataManager.getInstance().getEffectiveState(param1);
         if(_loc2_ == 0 && API.dataCenter.stats && param1.sellerId == API.dataCenter.stats.id)
         {
            return "下架";
         }
         if(_loc2_ == 2 && API.dataCenter.stats && param1.highestBidderId == API.dataCenter.stats.id)
         {
            return "领取";
         }
         if(_loc2_ == 3 && API.dataCenter.stats && param1.sellerId == API.dataCenter.stats.id)
         {
            return "取回";
         }
         if(_loc2_ == 4 && API.dataCenter.stats && param1.sellerId == API.dataCenter.stats.id)
         {
            return "取回";
         }
         return "";
      }
      
      private function getManageStateText(param1:AuctionLotInfo) : String
      {
         var _loc2_:int = AuctionDataManager.getInstance().getEffectiveState(param1);
         if(_loc2_ == 0)
         {
            return "公示中";
         }
         if(_loc2_ == 1)
         {
            return "竞拍中";
         }
         if(_loc2_ == 2)
         {
            return "待领取";
         }
         if(_loc2_ == 3 || _loc2_ == 4)
         {
            return "待取回";
         }
         return "已结束";
      }
      
      private function getAuctionTimeText(param1:AuctionLotInfo) : String
      {
         if(!param1)
         {
            return "--";
         }
         if(AuctionDataManager.getInstance().getEffectiveState(param1) <= 1)
         {
            return this.formatRemainText(AuctionDataManager.getInstance().getPhaseRemainSeconds(param1));
         }
         return "--";
      }
      
      private function isVisiblePublicLot(param1:AuctionLotInfo, param2:int, param3:Array) : Boolean
      {
         var _loc4_:int = AuctionDataManager.getInstance().getEffectiveState(param1);
         return _loc4_ == 0 || _loc4_ == 1;
      }
      
      private function getPublicStateText(param1:AuctionLotInfo) : String
      {
         var _loc2_:int = 0;
         if(!param1)
         {
            return "--";
         }
         _loc2_ = AuctionDataManager.getInstance().getEffectiveState(param1);
         if(_loc2_ == 0)
         {
            return "公示中";
         }
         if(_loc2_ == 1)
         {
            return "竞拍中";
         }
         if(_loc2_ == 2)
         {
            return "待领奖";
         }
         if(_loc2_ == 3)
         {
            return "待取回";
         }
         return "已结束";
      }
      
      private function getPublicStateColor(param1:AuctionLotInfo) : uint
      {
         var _loc2_:int = 0;
         if(!param1)
         {
            return UIConfig.UI_WHITE;
         }
         _loc2_ = AuctionDataManager.getInstance().getEffectiveState(param1);
         if(_loc2_ == 0)
         {
            return UIConfig.UI_YELLOW;
         }
         if(_loc2_ == 1)
         {
            return UIConfig.UI_GREEN;
         }
         return UIConfig.UI_WHITE;
      }
      
      private function formatRemainText(param1:int) : String
      {
         if(param1 <= 0)
         {
            return "00:00";
         }
         return this.padTime(int(param1 / 60)) + ":" + this.padTime(int(param1 % 60));
      }
      
      private function padTime(param1:int) : String
      {
         return param1 < 10 ? "0" + param1 : param1;
      }
      
      private function bottomCloseHandler(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      public function getBidWindowPosition() : Point
      {
         return this.localToGlobal(new Point(this._sellerPanel.x + 6,this._sellerPanel.y + 4));
      }
      
      private function timerHandler(param1:TimerEvent) : void
      {
         this.renderPublicLots();
         AuctionDataManager.getInstance().refreshTimedState();
      }
      
      private function rowOverHandler(param1:MouseEvent) : void
      {
         var _loc2_:Sprite = param1.currentTarget as Sprite;
         var _loc3_:DisplayObject = _loc2_ && _loc2_.numChildren > 0 ? _loc2_.getChildAt(0) : null;
         var _loc4_:DisplayObject = null;
         if(_loc2_ == null || _loc2_.name != "lot")
         {
            return;
         }
         if(_loc3_)
         {
            _loc3_.visible = true;
         }
         _loc4_ = _loc2_ && _loc2_.numChildren > 0 ? _loc2_.getChildAt(_loc2_.numChildren - 1) : null;
         if(_loc4_)
         {
            _loc4_.visible = true;
         }
      }
      
      private function rowOutHandler(param1:MouseEvent) : void
      {
         var _loc2_:Sprite = param1.currentTarget as Sprite;
         var _loc3_:DisplayObject = _loc2_ && _loc2_.numChildren > 0 ? _loc2_.getChildAt(0) : null;
         var _loc4_:DisplayObject = null;
         if(_loc2_ == null || _loc2_.name != "lot")
         {
            return;
         }
         if(_loc3_)
         {
            _loc3_.visible = false;
         }
         _loc4_ = _loc2_ && _loc2_.numChildren > 0 ? _loc2_.getChildAt(_loc2_.numChildren - 1) : null;
         if(_loc4_)
         {
            _loc4_.visible = false;
         }
      }
      
      private function publicRowClickHandler(param1:MouseEvent) : void
      {
         var _loc2_:Sprite = param1.currentTarget as Sprite;
         var _loc3_:int = 0;
         if(_loc2_ == null || _loc2_.name != "lot")
         {
            return;
         }
         _loc3_ = int(_loc2_.y / 56);
         if(_loc3_ < 0 || _loc3_ >= this._publicLots.length)
         {
            return;
         }
         UI.getInstance().content.showAuctionBidWindow(this._publicLots[_loc3_] as AuctionLotInfo);
      }
      
      private function clearContainer(param1:Sprite) : void
      {
         while(param1 && param1.numChildren > 0)
         {
            param1.removeChildAt(0);
         }
      }
   }
}

