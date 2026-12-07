package com.mxw.uifl.controls.char
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.jieYin.JieYinManager;
   import com.mxw.uifl.controls.jieYin.JieYinPanel;
   import com.mxw.uifl.controls.jingMai.JingMaiSource;
   import com.mxw.uifl.controls.jingMai.ShouLiJianPanel;
   import com.mxw.uifl.controls.jingMai.TongshuWindow;
   import com.mxw.uifl.controls.kunChong.KunChongManager;
   import com.mxw.uifl.controls.kunChong.KunChongPanel;
   import com.mxw.uifl.controls.lunhuiyan.LunHuiYanManager;
   import com.mxw.uifl.controls.lunhuiyan.LunHuiYanPanel;
   import com.mxw.uifl.controls.pet.SimplePetWindow;
   import com.mxw.uifl.controls.rouQuan.RouQuanPanel;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import com.mxw.uifl.events.TradeWindowEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class CharOtherWindow2 extends BaseCharWindow
   {
      
      private var _panelFlags:Array;
      
      private var kunChongPane:KunChongPanel;
      
      private var _data:Object;
      
      private var petPaneBg:Sprite;
      
      public var charPane:CharPane;
      
      private var petPane:SimplePetWindow;
      
      private var jieYinPanel:JieYinPanel;
      
      private var shouLiJianPane:ShouLiJianPanel;
      
      private var lunHuiYanPane:LunHuiYanPanel;
      
      private var tongshuPane:TongshuWindow;
      
      private var rouQuanPanel:RouQuanPanel;
      
      private var hokageCollectionPanel:HokageCollectionPanel;
      
      public function CharOtherWindow2()
      {
         super();
         this.init();
      }
      
      public function setLingQiData(param1:Array) : void
      {
         this.charPane.equipPane.setLingQiData(param1);
      }
      
      public function setRenJuData(param1:Array) : void
      {
         this.charPane.equipPane.setRenJuData(param1);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         UIConfig.otherCharData = null;
         UIConfig.otherEquipData = null;
         UIConfig.otherShenqiData = null;
         UIConfig.otherHunjieData = null;
         UIConfig.otherLingQiData = null;
         UIConfig.otherRenJuData = null;
         super.onCloseBtnClick(param1);
      }
      
      private function __trade(param1:TradeWindowEvent) : void
      {
         var _loc2_:TradeWindowEvent = new TradeWindowEvent(TradeWindowEvent.TRADE_INVITE);
         _loc2_.charId = param1.charId;
         EventManager.dispatchEvent(_loc2_);
         this.onCloseBtnClick(null);
      }
      
      private function init() : void
      {
         title = LangUtil.get("CHARACTOR_TITLE");
      }
      
      override protected function createGongFaPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         switch(_loc1_)
         {
            case "rouQuan":
               if(!this.rouQuanPanel)
               {
                  this.rouQuanPanel = new RouQuanPanel(false);
                  this.rouQuanPanel.x = this.charPane.x;
                  this.rouQuanPanel.y = this.charPane.y;
                  addChild(this.rouQuanPanel);
               }
               if(this._data)
               {
                  this.rouQuanPanel.resetView(this._data.rouquanState,this._data.rouquanEatCount);
               }
               _currentPanel = this.rouQuanPanel;
               break;
            case "kunChong":
               if(!this.kunChongPane)
               {
                  this.kunChongPane = new KunChongPanel(false);
                  this.kunChongPane.x = this.charPane.x;
                  this.kunChongPane.y = this.charPane.y;
                  addChild(this.kunChongPane);
               }
               if(this._data)
               {
                  this.kunChongPane.updateView(this._data.kunChongItems);
               }
               _currentPanel = this.kunChongPane;
         }
      }
      
      override protected function createBingQiPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         switch(_loc1_)
         {
            case "xieLunYan":
               if(!this.tongshuPane)
               {
                  this.tongshuPane = new TongshuWindow();
                  this.tongshuPane.readOnly = true;
                  this.tongshuPane.x = this.charPane.x;
                  this.tongshuPane.y = this.charPane.y;
                  addChild(this.tongshuPane);
               }
               if(this._data)
               {
                  this.tongshuPane.updateView(this._data.xielunyanStage,this._data.xielunyanCount);
               }
               _currentPanel = this.tongshuPane;
               break;
            case "lunHuiYan":
               if(!this.lunHuiYanPane)
               {
                  this.lunHuiYanPane = new LunHuiYanPanel(false);
                  this.lunHuiYanPane.x = this.charPane.x;
                  this.lunHuiYanPane.y = this.charPane.y;
                  addChild(this.lunHuiYanPane);
               }
               if(this._data)
               {
                  this.lunHuiYanPane.showInfo(this._data.lunhuiyanStage,this._data.lunhuiyanEatCount,this._data.lunhuiSkills);
               }
               _currentPanel = this.lunHuiYanPane;
         }
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
         setPanel(0,0);
         this.updateTabButtons();
         this.charPane.setData(param1);
         this.updateYiZhiLi();
      }
      
      private function __troopInvite(param1:TroopWindowEvent) : void
      {
         var _loc2_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.INVITE);
         _loc2_.charName = param1.charName;
         EventManager.dispatchEvent(_loc2_);
         this.onCloseBtnClick(null);
      }
      
      private function updateTabButtons() : void
      {
         var _loc1_:MButton3 = _tabBar.getItemByIndex(2);
         if(!SwitchController.XIELUNYAN_OFF || Boolean(this._data) && this._data.level >= LunHuiYanManager.OPEN_LEVEL)
         {
            _loc1_.visible = true;
         }
         else
         {
            _loc1_.visible = false;
         }
      }
      
      override public function initWindow() : void
      {
         this._data = UIConfig.otherCharData;
         this.updateTabButtons();
         this.createButtons();
         this.charPane.setData(this._data);
         this.charPane.equipPane.setData(UIConfig.otherEquipData);
         this.charPane.equipPane.setShenqiData(UIConfig.otherShenqiData);
         this.charPane.equipPane.setHunjieData(UIConfig.otherHunjieData);
         this.charPane.equipPane.setLingQiData(UIConfig.otherLingQiData);
         this.charPane.equipPane.setRenJuData(UIConfig.otherRenJuData);
         this.updateYiZhiLi();
      }
      
      public function setShenqiData(param1:Array) : void
      {
         this.charPane.equipPane.setShenqiData(param1);
      }
      
      override protected function createButtons() : void
      {
         var _loc1_:Array = new Array();
         this._panelFlags = new Array();
         _buttonContainer.buttonSize = [UIConfig.btn_width_four];
         switch(_tabIndex)
         {
            case 0:
               _loc1_.push(LangUtil.get("CHAR_TAB_BTN_1"));
               this._panelFlags.push("prop");
               _loc1_.push(LangUtil.get("CHAR_OTHER_TAB_BTN_2"));
               this._panelFlags.push("pet");
               if(this._data && this._data.level >= JingMaiSource.SHOU_LI_JIAN_LIMIT_LEVEL && !SwitchController.SHOULIJIAN_OFF)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_BTN_3"));
                  this._panelFlags.push("shouLiJian");
               }
               if(Boolean(this._data) && this._data.level >= JieYinManager.LIMIT_LEVEL)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_BTN_JIEYIN"));
                  this._panelFlags.push("jieYin");
               }
               _buttonContainer.dataProvider = _loc1_;
               break;
            case 1:
               _loc1_.push(LangUtil.get("ROUQUAN_TAB_NAME"));
               this._panelFlags = ["rouQuan"];
               if(Boolean(this._data) && this._data.level >= KunChongManager.LIMIT_LEVEL)
               {
                  _loc1_.push(LangUtil.get("KUNCHONG_TITLE"));
                  this._panelFlags.push("kunChong");
               }
               _buttonContainer.dataProvider = _loc1_;
               break;
            case 2:
               if(!SwitchController.XIELUNYAN_OFF)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_BTN_5"));
                  this._panelFlags.push("xieLunYan");
               }
               if(Boolean(this._data) && this._data.level >= LunHuiYanManager.OPEN_LEVEL)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_LUNHUIYAN"));
                  this._panelFlags.push("lunHuiYan");
               }
               _buttonContainer.dataProvider = _loc1_;
               break;
            case 3:
               _loc1_.push("角色变身卡");
               this._panelFlags.push("roleTransformCard");
               _loc1_.push("宠物变身卡");
               this._panelFlags.push("petTransformCard");
               _buttonContainer.buttonSize = [84];
               _buttonContainer.dataProvider = _loc1_;
               this.forceResizeButtons(84);
         }
         super.createButtons();
      }
      
      private function forceResizeButtons(param1:Number) : void
      {
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc4_:MButton3 = null;
         while(_loc2_ < _buttonContainer.numChildren)
         {
            _loc3_ = _buttonContainer.getChildAt(_loc2_);
            if(_loc3_ is MButton3)
            {
               _loc4_ = _loc3_ as MButton3;
               _loc4_.isScale9Grid = false;
               _loc4_.width = param1;
            }
            _loc2_++;
         }
      }
      
      private function updateYiZhiLi() : void
      {
         var _loc1_:int = 0;
         var _loc2_:String = null;
         if(this._data)
         {
            _loc1_ = YiZhiManager.getInstance().caculateYiZhiLi(this._data.spiritList);
            _loc2_ = YiZhiManager.getInstance().getYiZhiPropToopTioInfo(this._data.spiritList,_loc1_);
            this.charPane.setYiZhiData(_loc1_,_loc2_);
         }
      }
      
      override protected function createPanel() : void
      {
         if(Boolean(this.shouLiJianPane) && _currentPanel == this.shouLiJianPane)
         {
            this.shouLiJianPane.hideShouLiJian();
         }
         if(this.rouQuanPanel == _currentPanel && Boolean(this.rouQuanPanel))
         {
            this.rouQuanPanel.hideView();
         }
         if(this.kunChongPane == _currentPanel && Boolean(this.kunChongPane))
         {
            this.kunChongPane.hideView();
         }
         if(this.lunHuiYanPane == _currentPanel && Boolean(this.lunHuiYanPane))
         {
            this.lunHuiYanPane.hideView();
         }
         if(this.jieYinPanel == _currentPanel && Boolean(this.jieYinPanel))
         {
            this.jieYinPanel.hideView();
         }
         super.createPanel();
      }
      
      public function setHunjieData(param1:Array) : void
      {
         this.charPane.equipPane.setHunjieData(param1);
      }
      
      override protected function createCharPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         switch(_loc1_)
         {
            case "prop":
               if(!this.charPane)
               {
                  this.charPane = new CharPaneF();
                  this.charPane.addEventListener(TradeWindowEvent.TRADE_INVITE,this.__trade,false,0,true);
                  this.charPane.addEventListener(TroopWindowEvent.INVITE,this.__troopInvite,false,0,true);
                  this.charPane.isMyself = false;
               }
               _currentPanel = this.charPane;
               break;
            case "pet":
               if(!this.petPaneBg)
               {
                  this.petPaneBg = new MPane_background();
                  this.petPaneBg.width = 422;
                  this.petPaneBg.height = 366;
                  this.petPane = new SimplePetWindow();
                  this.petPane.x = -5;
                  this.petPane.y = -27;
                  this.petPaneBg.addChild(this.petPane);
               }
               if(this._data)
               {
                  this.petPane.setPetData(this._data.petList,this._data.petLimit);
               }
               _currentPanel = this.petPaneBg;
               break;
            case "shouLiJian":
               if(!this.shouLiJianPane)
               {
                  this.shouLiJianPane = new ShouLiJianPanel();
                  this.shouLiJianPane.x = this.charPane.x;
                  this.shouLiJianPane.y = this.charPane.y;
                  this.shouLiJianPane.isMyShouLiJian = false;
                  addChild(this.shouLiJianPane);
               }
               if(this._data)
               {
                  this.shouLiJianPane.shouLiJianTriger = this._data.anqiTrigger;
                  this.shouLiJianPane.otherAtk = this._data.atk;
                  this.shouLiJianPane.updateView(this._data.anqiStage,(this._data.anqiStage - 1) * 4 + this._data.anqiLevel,this._data.anqiMaster,false);
               }
               this.shouLiJianPane.showShouLiJIan();
               _currentPanel = this.shouLiJianPane;
               break;
            case "jieYin":
               if(!this.jieYinPanel)
               {
                  this.jieYinPanel = new JieYinPanel(false);
                  this.jieYinPanel.x = this.charPane.x;
                  this.jieYinPanel.y = this.charPane.y;
                  addChild(this.jieYinPanel);
               }
               if(this._data)
               {
                  this.jieYinPanel.resetView(this._data.jieYinState,this._data.jieYinEatCount);
               }
               _currentPanel = this.jieYinPanel;
         }
      }
      
      public function setEquipData(param1:Array) : void
      {
         this.charPane.equipPane.setData(param1);
      }
      
      public function setTradeInviteBtnEnabled(param1:Boolean) : void
      {
         this.charPane.pointInfoPane.tradeBtn.enabled = param1;
      }
      
      override protected function getTopTabNames() : Array
      {
         var _loc1_:Array = LangUtil.get("CHARWINDOE_TAB_NAMES").split("#");
         _loc1_.push("藏品图鉴");
         return _loc1_;
      }
      
      override protected function createHuoYingShouJiPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         if(!this.hokageCollectionPanel)
         {
            this.hokageCollectionPanel = new HokageCollectionPanel();
            this.hokageCollectionPanel.readOnly = true;
         }
         if(_loc1_ == "petTransformCard")
         {
            this.hokageCollectionPanel.category = HokageCollectionPanel.CATEGORY_PET;
         }
         else
         {
            this.hokageCollectionPanel.category = HokageCollectionPanel.CATEGORY_ROLE;
         }
         this.hokageCollectionPanel.setData(this.buildHokageData());
         _currentPanel = this.hokageCollectionPanel;
      }
      
      private function buildHokageData() : Object
      {
         var _loc1_:Object = {};
         if(this._data)
         {
            _loc1_.roleCatalog = this._data.roleCatalog != null ? this._data.roleCatalog : [];
            _loc1_.petCatalog = this._data.petCatalog != null ? this._data.petCatalog : [];
            _loc1_.roleCollected = this._data.roleCollected != null ? this._data.roleCollected : [];
            _loc1_.petCollected = this._data.petCollected != null ? this._data.petCollected : [];
         }
         else
         {
            _loc1_.roleCatalog = [];
            _loc1_.petCatalog = [];
            _loc1_.roleCollected = [];
            _loc1_.petCollected = [];
         }
         return _loc1_;
      }
   }
}

