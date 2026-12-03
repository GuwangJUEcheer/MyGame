package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import com.mxw.uifl.controls.skill.SkillCell;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.utils.ChatUtil;
   import com.mxw.uifl.utils.SkillUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   
   public class ConsortCellPane extends MWindow
   {
      
      private var hunjieAbility:Array;
      
      private var leaveWordScrollPannel:ScrollPane;
      
      private var fenshoukuaileBtn:MButton3;
      
      private var dingqingyupei:MLabel;
      
      public var msgId:int = 0;
      
      private var cell1:SkillCell;
      
      private var cell2:SkillCell;
      
      private var cell3:SkillCell;
      
      private var cell4:SkillCell;
      
      private var cell5:ItemWindowCell;
      
      private var cell6:SkillCell;
      
      private var cell7:SkillCell;
      
      private var cellSkill:Array;
      
      private var lastClickTime:int;
      
      private var tadeMaiBtn:MButton3;
      
      private var yupeinengli:MLabel;
      
      private var dongtayixiaBtn:MButton3;
      
      private var insteadBtn:MButton3;
      
      public var sourcePane:Sprite;
      
      private var cellDic:Dictionary;
      
      private var leaveWordBtn:MButton3;
      
      private var background2:Sprite;
      
      private var msgData:Array;
      
      private var conductMarriageBtn:MButton3;
      
      protected var dragManager:DragManager;
      
      private var gaobaiTf:MLabel;
      
      private var tadewugongBtn:MButton3;
      
      private var wuxueTf:MLabel;
      
      public function ConsortCellPane()
      {
         super();
         _isDrag = false;
         this.cellDic = new Dictionary();
         this.msgData = [];
         this.dragManager = DragManager.getInstance();
         this.createUi();
         this.newBtn();
         this.dolayout();
         EventManager.addEventListener(ChatEvent.LEAVE_WORD_DELETE,this.sendDeleteMsg);
      }
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         this.dragManager.createDragDataProxy(stage,param1.currentTarget.icon,param1.currentTarget.getCellValue(),DragManager.CONSORTCELLPANE);
         param1.currentTarget.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      public function setMsgData(param1:Array) : void
      {
         this.removeMsgDataAll();
         this.msgData = param1;
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            this.addMsgToContentPane(param1[_loc2_]);
            _loc2_++;
         }
      }
      
      private function getNextY(param1:Sprite) : int
      {
         var _loc4_:DisplayObject = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = param1.numChildren;
         var _loc3_:int = 0;
         if(this.isMaxVerticalPosition())
         {
            while(param1.numChildren > ChatUtil.DEFAULT_SHOW_CHAT_COUNT)
            {
               _loc4_ = param1.getChildAt(0);
               _loc5_ = _loc4_.height;
               param1.removeChildAt(0);
               _loc2_ = param1.numChildren;
               _loc6_ = 0;
               while(_loc6_ < _loc2_)
               {
                  param1.getChildAt(_loc6_).y = param1.getChildAt(_loc6_).y - _loc5_;
                  _loc6_++;
               }
            }
         }
         if(_loc2_ > 0)
         {
            _loc6_ = 0;
            while(_loc6_ < _loc2_)
            {
               _loc3_ += param1.getChildAt(_loc6_).height;
               _loc6_++;
            }
         }
         return _loc3_;
      }
      
      private function newBtn() : void
      {
         this.leaveWordBtn = new MButtonF();
         this.leaveWordBtn.isScale9Grid = false;
         this.leaveWordBtn.width = UIConfig.btn_width_four;
         this.leaveWordBtn.text = LangUtil.get("CONSOR_CELL_PANE_XINZENG_GAOBAI");
         this.leaveWordBtn.addEventListener(MouseEvent.CLICK,this.onClickLeaveWordBtn,false,0,true);
         addChild(this.leaveWordBtn);
         this.insteadBtn = new MButtonF();
         this.insteadBtn.width = UIConfig.btn_width_four;
         this.insteadBtn.text = LangUtil.get("CONSOR_CELL_PANE_GENGHUAN_JIEZHI");
         this.insteadBtn.addEventListener(MouseEvent.CLICK,this.onClickinsteadBtn,false,0,true);
         addChild(this.insteadBtn);
         this.fenshoukuaileBtn = new MButtonF();
         this.fenshoukuaileBtn.width = UIConfig.btn_width_four;
         this.fenshoukuaileBtn.text = LangUtil.get("CONSOR_CELL_PANE_FENSHOU_KUAILE");
         this.fenshoukuaileBtn.addEventListener(MouseEvent.CLICK,this.onClickYizhixiushuBtn,false,0,true);
         addChild(this.fenshoukuaileBtn);
         this.tadeMaiBtn = new MButtonF();
         this.tadeMaiBtn.width = UIConfig.btn_width_four;
         this.tadeMaiBtn.text = LangUtil.get("JIEHUN_TA_BAMEN");
         this.tadeMaiBtn.addEventListener(MouseEvent.CLICK,this.onClickTAdemaiBtn,false,0,true);
         addChild(this.tadeMaiBtn);
         this.conductMarriageBtn = new MButtonF();
         this.conductMarriageBtn.width = UIConfig.btn_width_four;
         this.conductMarriageBtn.text = LangUtil.get("CONSOR_CELL_PANE_JUBAN_HUNLI");
         this.conductMarriageBtn.addEventListener(MouseEvent.CLICK,this.onClickConductMarriageBtn,false,0,true);
         addChild(this.conductMarriageBtn);
         this.tadewugongBtn = new MButtonF();
         this.tadewugongBtn.width = UIConfig.btn_width_four;
         this.tadewugongBtn.text = LangUtil.get("OTHERSKILLWINDOW_TITLE");
         this.tadewugongBtn.addEventListener(MouseEvent.CLICK,this.onClickTAdewugongBtn,false,0,true);
         addChild(this.tadewugongBtn);
         this.dongtayixiaBtn = new MButtonF();
         this.dongtayixiaBtn.width = UIConfig.btn_width_four;
         this.dongtayixiaBtn.text = LangUtil.get("CONSOR_CELL_PANE_DONG_TA_YIXIA");
         this.dongtayixiaBtn.addEventListener(MouseEvent.CLICK,this.onClickDongtayixiaBtn,false,0,true);
         addChild(this.dongtayixiaBtn);
      }
      
      private function sendDeleteMsg(param1:ChatEvent) : void
      {
         API.client.Friend_requestDeleteMsg(param1.msgId);
      }
      
      private function onClickConductMarriageBtn(param1:MouseEvent) : void
      {
         if(Config.openJuBanHunYan)
         {
            MarryTableManager.getInstance().openMarryJuBanWindow(false);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("ZAN_SHI_WEI_KAI_FANG"));
         }
      }
      
      private function createUi() : void
      {
         background = new MPane_background();
         background.width = 190;
         background.height = 366;
         addChild(background);
         this.background2 = new MPane_background();
         this.background2.width = background.width - 10;
         this.background2.height = 122;
         addChild(this.background2);
         this.wuxueTf = BaseUtil.getLabel(LangUtil.get("CONSOR_CELL_PANE_FUQI_WUXUE"),16777215,true);
         this.setLabel(this.wuxueTf,0,0,this.background2.width,20);
         this.gaobaiTf = BaseUtil.getLabel(LangUtil.get("CONSOR_CELL_PANE_ZHENQING_GAOBAI"),16777215,true);
         this.setLabel(this.gaobaiTf,0,0,100,20);
         this.sourcePane = new Sprite();
         this.leaveWordScrollPannel = new ScrollPane();
         this.leaveWordScrollPannel.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.leaveWordScrollPannel.source = this.sourcePane;
         this.leaveWordScrollPannel.focusEnabled = false;
         addChild(this.leaveWordScrollPannel);
         this.leaveWordScrollPannel.update();
         this.dingqingyupei = BaseUtil.getLabel(LangUtil.get("CONSOR_CELL_PANE_DINGQING_YUPEI"),16777215,true);
         this.setLabel(this.dingqingyupei,0,0,60,20);
         this.yupeinengli = BaseUtil.getLabel(LangUtil.get("CONSOR_CELL_PANE_YUPEI_NENGLI"),16777215,true);
         this.setLabel(this.yupeinengli,0,0,50,20);
         this.cell1 = new SkillCellF();
         this.cell1.floorText.text = "";
         addChild(this.cell1);
         this.cell2 = new SkillCellF();
         this.cell2.floorText.text = "";
         addChild(this.cell2);
         this.cell3 = new SkillCellF();
         this.cell3.floorText.text = "";
         addChild(this.cell3);
         this.cell4 = new SkillCellF();
         this.cell4.floorText.text = "";
         addChild(this.cell4);
         this.cell5 = new ItemWindowCell();
         addChild(this.cell5);
         this.cell6 = new SkillCellF();
         this.cell6.floorText.text = "";
         addChild(this.cell6);
         this.cell7 = new SkillCellF();
         this.cell7.floorText.text = "";
         addChild(this.cell7);
         this.hunjieAbility = [this.cell6,this.cell7];
         this.cellSkill = [this.cell1,this.cell2,this.cell3,this.cell4];
         var _loc1_:Array = [this.cell1,this.cell2,this.cell3,this.cell4,this.cell6,this.cell7];
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc1_[_loc2_].isShowIcon = false;
            _loc1_[_loc2_].addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onDownCell);
            _loc1_[_loc2_].addEventListener(MSpriteEvent.MSPRITE_UP,this.onUpCell);
            _loc1_[_loc2_].addEventListener(MSpriteEvent.MSPRITE_OUT,this.onOutCell);
            _loc2_++;
         }
      }
      
      private function onClickTAdewugongBtn(param1:MouseEvent) : void
      {
         API.client.requestTaSkill();
      }
      
      private function onClickTAdemaiBtn(param1:MouseEvent) : void
      {
         if(ConsorPaneController.getInstance()._isOnline)
         {
            API.client.requestTaMai();
         }
         else
         {
            API.ui.addNotice(LangUtil.get("TA_BUZAIXIAN"));
         }
      }
      
      public function setFuqiSkill(param1:Array) : void
      {
         var _loc2_:int = int(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.cellSkill[_loc3_])
            {
               this.cellDic[param1[_loc3_].id] = this.cellSkill[_loc3_];
               this.cellSkill[_loc3_].setCellValue(param1[_loc3_]);
               this.cellSkill[_loc3_].setSkillIcon();
               this.updateSingleData(param1[_loc3_]);
            }
            _loc3_++;
         }
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         param1.adjustContent = false;
         addChild(param1);
      }
      
      public function updateUi() : void
      {
         this.setEnabledBtn();
         this.setCellFilters();
      }
      
      private function createMsgBox(param1:String) : LeaveWordWindowCell
      {
         var _loc2_:LeaveWordWindowCell = new LeaveWordWindowCell();
         _loc2_.width = this.leaveWordScrollPannel.width;
         _loc2_.text(param1);
         return _loc2_;
      }
      
      private function isMaxVerticalPosition() : Boolean
      {
         return this.leaveWordScrollPannel.verticalScrollPosition == this.leaveWordScrollPannel.maxVerticalScrollPosition;
      }
      
      public function setHunjieAbility(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            SkillCell(this.hunjieAbility[_loc2_]).setCellValue(param1[_loc2_]);
            SkillCell(this.hunjieAbility[_loc2_]).floorText.text = param1[_loc2_].floor;
            SkillCell(this.hunjieAbility[_loc2_]).setSkillIcon();
            _loc2_++;
         }
      }
      
      private function onDownCell(param1:MSpriteEvent) : void
      {
         var _loc2_:Object = param1.currentTarget.getCellValue();
         if(_loc2_)
         {
            if(this.dragManager.dragData == null && _loc2_.type == SkillUtil.TYPE_ACTIVE && _loc2_.floor > 0)
            {
               param1.currentTarget.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
            }
         }
      }
      
      public function addMsgToContentPane(param1:Object) : void
      {
         var _loc2_:LeaveWordWindowCell = this.createMsgBox(param1.message);
         _loc2_.data = param1;
         _loc2_.y = this.getNextY(this.sourcePane);
         this.sourcePane.addChild(_loc2_);
         this.updateChatScrollPane();
      }
      
      private function onClickLeaveWordBtn(param1:MouseEvent) : void
      {
         if(ConsorPaneController.getInstance().chatMsgListData.length >= ConsorPaneController.DEFAULT_SHOW_CHAT_COUNT)
         {
            API.ui.addNotice(LangUtil.get("ZHENQING_GAOBAI_DAYU_ZUIDAZHI"));
            return;
         }
         API.ui.content.showLeaveWordWindow();
      }
      
      private function onUpCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         if(this.dragManager.dragData)
         {
            this.dragManager.removeDragDataProxy();
         }
      }
      
      private function setEnabledBtn() : void
      {
         this.leaveWordBtn.enabled = this.insteadBtn.enabled = this.fenshoukuaileBtn.enabled = this.tadeMaiBtn.enabled = this.conductMarriageBtn.enabled = this.tadewugongBtn.enabled = this.dongtayixiaBtn.enabled = WeddingWindowController.getInstance().isWedding;
      }
      
      private function onClickinsteadBtn(param1:MouseEvent) : void
      {
         API.ui.content.showUpdateHunjieWindow();
         if(API.ui.content.updateHunjieWindow)
         {
            UpdateHunjieWindowController.getInstance().setCurHunjieData();
         }
      }
      
      public function setHunjieItemData(param1:Object) : void
      {
         ItemWindowCell(this.cell5).setCellValue(param1);
      }
      
      private function onClickYizhixiushuBtn(param1:MouseEvent) : void
      {
         API.ui.content.showDivorceWindow();
      }
      
      public function removehunjieItemData() : void
      {
         ItemWindowCell(this.cell5).removeData();
         var _loc1_:int = 0;
         while(_loc1_ < this.hunjieAbility.length)
         {
            SkillCell(this.hunjieAbility[_loc1_]).removeData();
            _loc1_++;
         }
      }
      
      public function updateSingleData(param1:Object) : void
      {
         var _loc3_:Object = null;
         var _loc2_:SkillCell = this.cellDic[param1.id];
         if(_loc2_)
         {
            _loc3_ = _loc2_.getCellValue();
            _loc2_.setCellValue(param1);
            if(!_loc2_.icon)
            {
               _loc2_.setSkillIcon();
            }
            if(_loc2_.icon)
            {
               _loc2_.icon.filters = param1.floor > 0 ? null : Style.getDisableFilter();
            }
         }
      }
      
      private function updateChatScrollPane() : void
      {
         if(this.leaveWordScrollPannel.verticalScrollPosition != this.leaveWordScrollPannel.maxVerticalScrollPosition)
         {
            this.leaveWordScrollPannel.update();
         }
         else
         {
            this.leaveWordScrollPannel.update();
            this.leaveWordScrollPannel.verticalScrollPosition = this.leaveWordScrollPannel.maxVerticalScrollPosition;
         }
      }
      
      private function onOutCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      override public function get width() : Number
      {
         return background.width;
      }
      
      private function dolayout() : void
      {
         this.wuxueTf.x = 5;
         this.wuxueTf.y = 2;
         this.cell1.x = this.wuxueTf.x;
         this.cell1.y = this.wuxueTf.y + this.wuxueTf.height;
         this.cell2.x = this.cell1.x + this.cell1.width + 1;
         this.cell3.x = this.cell2.x + this.cell2.width + 1;
         this.cell4.x = this.cell3.x + this.cell3.width + 1;
         this.cell2.y = this.cell3.y = this.cell4.y = this.cell1.y;
         this.gaobaiTf.x = this.wuxueTf.x;
         this.gaobaiTf.y = this.cell1.y + this.cell1.height + 4;
         this.leaveWordBtn.x = this.gaobaiTf.x + this.gaobaiTf.textWidth + 20;
         this.leaveWordBtn.y = this.gaobaiTf.y;
         this.background2.x = 5;
         this.background2.y = this.gaobaiTf.y + this.gaobaiTf.height + 4;
         this.leaveWordScrollPannel.width = this.background2.width - 4;
         this.leaveWordScrollPannel.height = this.background2.height - 4;
         this.leaveWordScrollPannel.x = this.background2.x;
         this.leaveWordScrollPannel.y = this.background2.y;
         this.dingqingyupei.y = this.background2.y + this.background2.height + 4;
         this.yupeinengli.y = this.dingqingyupei.y;
         this.cell5.x = 16;
         this.cell5.y = this.dingqingyupei.y + this.dingqingyupei.height + 4;
         this.cell6.x = 80;
         this.cell7.x = this.cell6.x + this.cell6.width + 1;
         this.cell6.y = this.cell7.y = this.cell5.y;
         this.yupeinengli.x = this.cell6.x + (this.cell6.width * 2 + 1 - this.dingqingyupei.textWidth) / 2;
         this.dingqingyupei.x = this.cell5.x + (this.cell5.width - this.dingqingyupei.textWidth) / 2;
         this.insteadBtn.x = (background.width - this.insteadBtn.width * 2) / 3;
         this.insteadBtn.y = this.cell5.y + this.cell5.height + 4;
         this.fenshoukuaileBtn.x = this.insteadBtn.x + this.insteadBtn.width + (background.width - this.insteadBtn.width * 2) / 3;
         this.fenshoukuaileBtn.y = this.insteadBtn.y;
         this.tadeMaiBtn.x = this.tadewugongBtn.x = this.insteadBtn.x;
         this.tadeMaiBtn.y = this.insteadBtn.y + this.insteadBtn.height + 2;
         this.tadewugongBtn.y = this.tadeMaiBtn.y + this.tadeMaiBtn.height + 2;
         this.conductMarriageBtn.x = this.dongtayixiaBtn.x = this.fenshoukuaileBtn.x;
         this.conductMarriageBtn.y = this.fenshoukuaileBtn.y + this.fenshoukuaileBtn.height + 2;
         this.dongtayixiaBtn.y = this.conductMarriageBtn.y + this.conductMarriageBtn.height + 2;
         this.leaveWordBtn.x = this.fenshoukuaileBtn.x;
      }
      
      private function setCellFilters() : void
      {
      }
      
      public function removeMsgDataAll() : void
      {
         var _loc1_:DisplayObject = null;
         while(this.sourcePane.numChildren > 0)
         {
            _loc1_ = this.sourcePane.getChildAt(0);
            this.sourcePane.removeChild(_loc1_);
            _loc1_ = null;
         }
         this.leaveWordScrollPannel.update();
      }
      
      private function onClickDongtayixiaBtn(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         if(ConsorPaneController.getInstance()._isOnline)
         {
            _loc2_ = getTimer();
            if(_loc2_ - this.lastClickTime > ConsorPaneController.DONG_TA_TIME)
            {
               this.lastClickTime = _loc2_;
               API.client.Friend_requestDongta();
            }
            else
            {
               API.ui.addNotice(LangUtil.get("SAN_MIAO_FAYICI"));
            }
         }
         else
         {
            API.ui.addNotice(LangUtil.get("TA_BUZAIXIAN"));
         }
      }
   }
}

