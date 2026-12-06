package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.net.client.handlers.channel.LingEquipProcessor;
   import com.mxw.uifl.controls.lingQi.LingQiCell;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.byakugan.ByakuganManager;
   import com.mxw.uifl.controls.jieYin.JieYinManager;
   import com.mxw.uifl.controls.jieYin.JieYinPanel;
   import com.mxw.uifl.controls.jingMai.JingMaiPanel;
   import com.mxw.uifl.controls.jingMai.JingMaiSource;
   import com.mxw.uifl.controls.jingMai.ShouLiJianPanel;
   import com.mxw.uifl.controls.jingMai.TishengTongshuPanel;
   import com.mxw.uifl.controls.jingMai.TongshuSource;
   import com.mxw.uifl.controls.jingMai.TongshuWindow;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.kunChong.KunChongManager;
   import com.mxw.uifl.controls.kunChong.KunChongPanel;
   import com.mxw.uifl.controls.lunhuiyan.LunHuiYanManager;
   import com.mxw.uifl.controls.lunhuiyan.LunHuiYanPanel;
   import com.mxw.uifl.controls.rouQuan.RouQuanManager;
   import com.mxw.uifl.controls.rouQuan.RouQuanPanel;
   import com.mxw.uifl.controls.sage.SageManager;
   import com.mxw.uifl.events.CharWindowEvent;
   import com.mxw.uifl.events.ItemEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import gs.TweenLite;
   
   public class CharWindow2 extends BaseCharWindow
   {
      
      private var _panelFlags:Array;
      
      private var jingMaiPanel:JingMaiPanel;
      
      private var _curXielunyanStage:int;
      
      public var lunHuiYanPanel:LunHuiYanPanel;
      
      private var tongshuPanel:TongshuWindow;
      
      public var rouQuanPanel:RouQuanPanel;
      
      private var shouLiJianPanel:ShouLiJianPanel;
      
      public var kunChongPanel:KunChongPanel;
      
      public var tishengPanel:TishengTongshuPanel;
      
      private var dragManager:DragManager;
      
      public var charPane:CharPane;
      
      public var jieYinPanel:JieYinPanel;
      
      private var hokageCollectionPanel:HokageCollectionPanel;
      
      private var hokageCollectionData:Object;
      
      private var isLoadedEquips:Boolean = false;
      
      private var maskPane:Sprite;
      
      private var lingQiSubPanel:Sprite;
      
      private var lingQiSubBody:Sprite;
      
      private var lastCharData:Object;
      
      public function CharWindow2()
      {
         super();
         dats = [];
         this.init();
      }
      
      public function clearEquipSlot(param1:int) : void
      {
         this.charPane.equipPane.clearSlot(param1);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.dragManager.dragData != null && !UIConfig.isEnableMove)
         {
            this.dragManager.removeDragDataProxy();
         }
         this.charPane.addPointPane.resetData();
         JingMaiSource.getInstance().showChongMaiProgress(false);
         super.onCloseBtnClick(param1);
         TongshuSource.getInstance()._isZidong = false;
         if(this.rouQuanPanel)
         {
            this.rouQuanPanel.hideView();
         }
         if(this.jieYinPanel)
         {
            this.jieYinPanel.hideView();
         }
      }
      
      public function setEquipLingQiData(param1:Array) : void
      {
         this.charPane.equipPane.setLingQiData(param1);
      }
      
      public function setEquipRenJuData(param1:Array) : void
      {
         this.charPane.equipPane.setRenJuData(param1);
      }
      
      public function setAbilityPoint(param1:int) : void
      {
         this.charPane.setAbilityPoint(param1);
      }
      
      override protected function createGongFaPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         switch(_loc1_)
         {
            case "baMen":
               if(!this.jingMaiPanel)
               {
                  this.jingMaiPanel = new JingMaiPanel();
               }
               _currentPanel = this.jingMaiPanel;
               break;
            case "rouQuan":
               if(!this.rouQuanPanel)
               {
                  this.rouQuanPanel = new RouQuanPanel(true);
               }
               this.rouQuanPanel.resetView(RouQuanManager.getInstance().rouQuanStage,RouQuanManager.getInstance().rouQuanCount);
               _currentPanel = this.rouQuanPanel;
               break;
            case "kunChong":
               if(API.dataCenter.stats.level < KunChongManager.LIMIT_LEVEL)
               {
                  API.ui.addNotice(CN.replaceString(LangUtil.get("KUNCHONG_OPEN_PROMPT"),KunChongManager.LIMIT_LEVEL));
                  return;
               }
               if(!this.kunChongPanel)
               {
                  this.kunChongPanel = new KunChongPanel(true);
               }
               this.kunChongPanel.updateView(KunChongManager.getInstance().kunChongItems);
               _currentPanel = this.kunChongPanel;
         }
      }
      
      public function updateTishengTongshuView() : void
      {
         var _loc1_:TongshuSource = null;
         if(this.tishengPanel)
         {
            _loc1_ = TongshuSource.getInstance();
            this.tishengPanel.updateView(this._curXielunyanStage,_loc1_._zhufuzhi);
         }
      }
      
      public function onLevelChanged() : void
      {
         this.createButtons();
         this.updateTabButtons();
      }
      
      private function init() : void
      {
         isDestroy = false;
         this.dragManager = DragManager.getInstance();
         title = LangUtil.get("CHARACTOR_TITLE");
         EventManager.addEventListener(CharWindowEvent.STARTMOVE,this.startMove);
      }
      
      public function updateShouLiJianView() : void
      {
         var _loc1_:JingMaiSource = null;
         if(this.shouLiJianPanel)
         {
            _loc1_ = JingMaiSource.getInstance();
            this.shouLiJianPanel.updateView(_loc1_.shouLiJianStage,_loc1_.shouLiJianRealLevel,_loc1_.shouLiJianMaster,_loc1_.isOpenShouLiJian);
         }
      }
      
      public function clearEquipSlotLingQi(param1:int) : void
      {
         this.charPane.equipPane.clearSlotLingQi(param1);
      }
      
      public function clearEquipSlotRenJu(param1:int) : void
      {
         this.charPane.equipPane.clearSlotRenJu(param1);
      }
      
      public function updateTongshuView() : void
      {
         var _loc1_:TongshuSource = null;
         if(this.tongshuPanel)
         {
            _loc1_ = TongshuSource.getInstance();
            this.tongshuPanel.updateView(_loc1_._stage,_loc1_._count);
         }
      }
      
      public function changeShouLiJianTab() : void
      {
         setPanel(0,1);
      }
      
      public function setFame(param1:String) : void
      {
         this.charPane.setFame(param1);
      }
      
      public function changeCharTab() : void
      {
         setPanel(0,0);
      }
      
      override public function initWindow() : void
      {
         super.initWindow();
         if(KuaFuManager.getInstance().isInKuaFuBattle)
         {
            setPanel(0,0);
         }
         else
         {
            this.onLevelChanged();
         }
      }
      
      public function setEquipSingleHunjieData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleHunjieData(param1);
      }
      
      public function setFamilyName(param1:String) : void
      {
         this.charPane.setFamilyName(param1);
      }
      
      public function setMyImgChar(param1:int) : void
      {
         this.charPane.setMyImgChar(param1);
      }
      
      public function setData(param1:Object) : void
      {
         this.lastCharData = param1;
         this.charPane.setData(param1);
         this.setAbilityPoint(param1.ability);
      }
      
      public function setEquipSingleData(param1:Object) : void
      {
         this.initEquips();
         this.charPane.equipPane.setSingleData(param1);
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
                  this.charPane.addEventListener(ItemEvent.USE,this._useItem,false,0,true);
                  this.charPane.isMyself = true;
               }
               _currentPanel = this.charPane;
               break;
            case "shouLiJian":
               if(API.dataCenter.stats.level < JingMaiSource.SHOU_LI_JIAN_LIMIT_LEVEL)
               {
                  API.ui.addNotice(CN.replaceString(CN.CHAR_OPEN_SHOULIJIAN_TAB_PRPMPT,JingMaiSource.SHOU_LI_JIAN_LIMIT_LEVEL));
                  return;
               }
               if(!this.shouLiJianPanel)
               {
                  this.shouLiJianPanel = new ShouLiJianPanel();
                  this.shouLiJianPanel.isMyShouLiJian = true;
                  this.updateShouLiJianView();
               }
               this.shouLiJianPanel.showShouLiJIan();
               _currentPanel = this.shouLiJianPanel;
               break;
            case "jieYin":
               if(API.dataCenter.stats.level < JieYinManager.LIMIT_LEVEL)
               {
                  API.ui.addNotice(CN.replaceString(LangUtil.get("JIEYIN_OPEN_PROMPT"),JieYinManager.LIMIT_LEVEL));
                  return;
               }
               if(!this.jieYinPanel)
               {
                  this.jieYinPanel = new JieYinPanel(true);
               }
               this.jieYinPanel.resetView(JieYinManager.getInstance().jieYinStage,JieYinManager.getInstance().jieYinCount);
               this.jieYinPanel.updateZhiZhen(JieYinManager.getInstance().currentJieYinStage);
               _currentPanel = this.jieYinPanel;
               break;
            case "sage":
               SageManager.getInstance().panel.refresh();
               _currentPanel = SageManager.getInstance().panel;
               break;
            case "lingQiSub":
               if(!this.lingQiSubPanel)
               {
                  this.lingQiSubPanel = this.createLingQiSubPanel();
                  LingEquipProcessor.onSubData = this.refreshLingQiSubPanel;
               }
               this.refreshLingQiSubPanel();
               API.client.requestLingQiFaceList();
               _currentPanel = this.lingQiSubPanel;
         }
      }
      
      private function createLingQiSubPanel() : Sprite
      {
         var _loc1_:Sprite = new Sprite();
         var _loc2_:DisplayObject = new MPane_background();
         _loc2_.width = 421;
         _loc2_.height = 367;
         _loc1_.addChild(_loc2_);
         this.lingQiSubBody = new Sprite();
         _loc1_.addChild(this.lingQiSubBody);
         return _loc1_;
      }
      
      private function lingQiSubText(param1:String, param2:uint, param3:int, param4:Number, param5:Number, param6:Number) : TextField
      {
         var _loc7_:TextField = new TextField();
         _loc7_.defaultTextFormat = new TextFormat(CN.COMMON_FONT,param3,param2,param3 > 13);
         _loc7_.text = param1;
         _loc7_.x = param4;
         _loc7_.y = param5;
         _loc7_.width = param6;
         _loc7_.height = param3 + 8;
         _loc7_.mouseEnabled = false;
         _loc7_.selectable = false;
         this.lingQiSubBody.addChild(_loc7_);
         return _loc7_;
      }
      
      private function lingQiSubButton(param1:String, param2:Number, param3:Number, param4:Number, param5:int, param6:Function) : void
      {
         var _loc7_:MButtonF = new MButtonF();
         _loc7_.isScale9Grid = true;
         _loc7_.text = param1;
         _loc7_.width = param4;
         _loc7_.name = String(param5);
         _loc7_.x = param2;
         _loc7_.y = param3;
         _loc7_.addEventListener(MouseEvent.CLICK,param6);
         this.lingQiSubBody.addChild(_loc7_);
      }
      
      public function refreshLingQiSubPanel() : void
      {
         var _loc2_:LingQiCell = null;
         var _loc3_:Object = null;
         var _loc5_:Number = NaN;
         var _loc6_:int = 0;
         if(!this.lingQiSubBody)
         {
            return;
         }
         while(this.lingQiSubBody.numChildren > 0)
         {
            this.lingQiSubBody.removeChildAt(0);
         }
         var _loc1_:Object = this.lastCharData ? this.lastCharData : {};
         this.lingQiSubText("等级  " + (_loc1_.level != null ? _loc1_.level : "-"),16777215,13,14,12,190);
         this.lingQiSubText("经验  " + (_loc1_.experience != null ? _loc1_.experience + " / " + _loc1_.maxExp : "-"),16777215,13,160,12,250);
         this.lingQiSubText("攻击  " + (_loc1_.atk != null ? _loc1_.atk : "-"),16777215,13,14,38,190);
         this.lingQiSubText("防御  " + (_loc1_.def != null ? _loc1_.def : "-"),16777215,13,160,38,190);
         this.lingQiSubText("潜力点  " + (_loc1_.ability != null ? _loc1_.ability : "-"),16777215,13,14,64,190);
         this.lingQiSubText("主灵器",16763955,13,60,100,80);
         this.lingQiSubText("副灵器",16763955,13,200,100,80);
         _loc2_ = new LingQiCell();
         _loc2_.x = 60;
         _loc2_.y = 124;
         _loc3_ = API.dataCenter.getItemBySlotFromList(API.dataCenter.lingQiItems,-23);
         if(_loc3_)
         {
            _loc2_.setCellValue(_loc3_);
         }
         this.lingQiSubBody.addChild(_loc2_);
         var _loc4_:LingQiCell = new LingQiCell();
         _loc4_.x = 200;
         _loc4_.y = 124;
         if(LingEquipProcessor.subItemId > 0)
         {
            _loc4_.setCellValue(ItemFactory.createSingleItem(LingEquipProcessor.subItemId));
            this.lingQiSubButton("卸下",196,186,70,0,this.onLingQiSubUnequip);
         }
         this.lingQiSubBody.addChild(_loc4_);
         this.lingQiSubText("背包里的灵器：",16763955,13,14,222,200);
         var _loc7_:Array = LingEquipProcessor.subBag;
         if(!_loc7_ || _loc7_.length == 0)
         {
            this.lingQiSubText("背包里没有灵器",13421772,12,14,248,300);
            return;
         }
         _loc5_ = 246;
         _loc6_ = 0;
         while(_loc6_ < _loc7_.length)
         {
            this.lingQiSubText(StringTool.getItemString(int(_loc7_[_loc6_].itemId)),16777215,12,14,_loc5_ + 4,280);
            this.lingQiSubButton("装备到副格",300,_loc5_,100,int(_loc7_[_loc6_].slot),this.onLingQiSubEquip);
            _loc5_ += 28;
            _loc6_++;
         }
      }
      
      private function onLingQiSubEquip(param1:MouseEvent) : void
      {
         if(LingEquipProcessor.current)
         {
            LingEquipProcessor.current.requestLingQiSubEquip(int(param1.currentTarget.name));
         }
      }
      
      private function onLingQiSubUnequip(param1:MouseEvent) : void
      {
         if(LingEquipProcessor.current)
         {
            LingEquipProcessor.current.requestLingQiSubUnequip();
         }
      }
      
      public function clearLingQiEquipSlot(param1:int) : void
      {
         this.charPane.equipPane.clearLingQiEquipSlot(param1);
      }
      
      public function clearRenJuEquipSlot(param1:int) : void
      {
         this.charPane.equipPane.clearRenJuEquipSlot(param1);
      }
      
      public function setEquipSingleShenQiData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleShenQiData(param1);
      }
      
      public function setEquipData(param1:Array) : void
      {
         if(UIConfig._isDataEquipWindow)
         {
            this.charPane.equipPane.setData(param1);
         }
      }
      
      private function onFinishTween() : void
      {
         this.updateTishengTongshuView();
      }
      
      public function setEquipHunjieData(param1:Array) : void
      {
         this.charPane.equipPane.setHunjieData(param1);
      }
      
      public function clearEquipSlotHunjie(param1:int) : void
      {
         this.charPane.equipPane.clearSlotHunjie(param1);
      }
      
      public function changeEightDoorTab() : void
      {
         setPanel(1,0);
      }
      
      override protected function onDatReady() : void
      {
         this.charPane.equipPane.onDatReady();
      }
      
      public function setEquipShenQiData(param1:Array) : void
      {
         this.charPane.equipPane.setShenqiData(param1);
      }
      
      override protected function createBingQiPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         switch(_loc1_)
         {
            case "xieLunYan":
               if(!this.tongshuPanel)
               {
                  this.tongshuPanel = new TongshuWindow();
                  this.updateTongshuView();
               }
               _currentPanel = this.tongshuPanel;
               break;
            case "lunHuiYan":
               if(API.dataCenter.stats.level >= LunHuiYanManager.OPEN_LEVEL)
               {
                  if(!this.lunHuiYanPanel)
                  {
                     this.lunHuiYanPanel = new LunHuiYanPanel(true);
                  }
                  this.lunHuiYanPanel.showInfo(LunHuiYanManager.getInstance().currJieShu,LunHuiYanManager.getInstance().currJingHunCount);
                  _currentPanel = this.lunHuiYanPanel;
                  break;
               }
               API.ui.addNotice(CN.replaceString(LangUtil.get("LUNHUIYAN_OPEN_PROMPT"),LunHuiYanManager.OPEN_LEVEL));
               return;
            case "byakugan":
               ByakuganManager.getInstance().panel.refresh();
               _currentPanel = ByakuganManager.getInstance().panel;
               break;
            case "sage":
               SageManager.getInstance().panel.refresh();
               _currentPanel = SageManager.getInstance().panel;
         }
      }
      
      override protected function createHuoYingShouJiPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         if(!this.hokageCollectionPanel)
         {
            this.hokageCollectionPanel = new HokageCollectionPanel();
         }
         if(_loc1_ == "petTransformCard")
         {
            this.hokageCollectionPanel.category = HokageCollectionPanel.CATEGORY_PET;
         }
         else
         {
            this.hokageCollectionPanel.category = HokageCollectionPanel.CATEGORY_ROLE;
         }
         if(this.hokageCollectionData)
         {
            this.hokageCollectionPanel.setData(this.hokageCollectionData);
         }
         this.hokageCollectionPanel.requestData();
         _currentPanel = this.hokageCollectionPanel;
      }
      
      private function startMove(param1:CharWindowEvent) : void
      {
         if(!this.tishengPanel)
         {
            this.tishengPanel = new TishengTongshuPanel();
            this.tishengPanel.x = _content.x;
            this.tishengPanel.y = background.height;
            addChild(this.tishengPanel);
         }
         this._curXielunyanStage = param1.stage;
         if(!this.maskPane)
         {
            this.maskPane = BaseUtil.createMask(this,this.tishengPanel,this.tishengPanel.x,background.height - this.tishengPanel.height);
         }
         if(this.tishengPanel.y >= background.height)
         {
            TongshuSource.getInstance()._isStartMove = true;
            this.tishengPanel.setZidongBtnText(TishengTongshuPanel.ZIDONG_TYPE1);
            TweenLite.to(this.tishengPanel,0.6,{
               "y":background.height - this.tishengPanel.height,
               "onComplete":this.onFinishTween
            });
         }
         else
         {
            TongshuSource.getInstance()._isStartMove = false;
            TweenLite.to(this.tishengPanel,0.6,{"y":background.height});
         }
      }
      
      private function updateTabButtons() : void
      {
         var _loc1_:MButton3 = _tabBar.getItemByIndex(2);
         if(SwitchController.XIELUNYAN_OFF && (Boolean(API.dataCenter.stats) && API.dataCenter.stats.level < LunHuiYanManager.OPEN_LEVEL))
         {
            _loc1_.visible = false;
         }
         else
         {
            _loc1_.visible = true;
         }
      }
      
      public function setYiZhiData(param1:int, param2:String) : void
      {
         this.charPane.setYiZhiData(param1,param2);
      }
      
      override protected function selectedTabButtonHandler(param1:Event) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         super.selectedTabButtonHandler(param1);
      }
      
      public function updateEquipSingleData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleData(param1);
      }
      
      public function clearEquipSlotShenQi(param1:int) : void
      {
         this.charPane.equipPane.clearSlotShenQi(param1);
      }
      
      override protected function createPanel() : void
      {
         if(this.shouLiJianPanel == _currentPanel && Boolean(this.shouLiJianPanel))
         {
            this.shouLiJianPanel.hideShouLiJian();
         }
         if(this.rouQuanPanel == _currentPanel && Boolean(this.rouQuanPanel))
         {
            this.rouQuanPanel.hideView();
         }
         if(this.kunChongPanel == _currentPanel && Boolean(this.kunChongPanel))
         {
            this.kunChongPanel.hideView();
         }
         if(this.lunHuiYanPanel == _currentPanel && Boolean(this.lunHuiYanPanel))
         {
            this.lunHuiYanPanel.hideView();
         }
         if(this.jieYinPanel == _currentPanel && Boolean(this.jieYinPanel))
         {
            this.jieYinPanel.hideView();
         }
         super.createPanel();
         if(this.tishengPanel)
         {
            this.tishengPanel.visible = this.tongshuPanel == _currentPanel;
            TongshuSource.getInstance()._isZidong = this.tishengPanel.visible;
         }
      }
      
      public function setEquipSingleLingQiData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleLingQiData(param1);
      }
      
      public function setEquipSingleRenJuData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleRenJuData(param1);
      }
      
      public function initEquips() : void
      {
         var _loc1_:Array = null;
         if(!this.isLoadedEquips)
         {
            _loc1_ = ItemFactory.createInitEqpedItems(API.dataCenter.equippedItems);
            this.setEquipData(_loc1_);
            this.isLoadedEquips = true;
         }
      }
      
      public function updateShouLiJianTriggle() : void
      {
         if(this.shouLiJianPanel)
         {
            this.shouLiJianPanel.updateTriggle();
         }
      }
      
      private function _useItem(param1:ItemEvent) : void
      {
         var _loc2_:ItemEvent = new ItemEvent(ItemEvent.CHAR_WINDOW_USE);
         _loc2_.data = param1.data;
         EventManager.dispatchEvent(_loc2_);
      }
      
      override protected function createButtons() : void
      {
         var _loc1_:Array = new Array();
         this._panelFlags = new Array();
         _buttonContainer.buttonSize = [UIConfig.btn_width_four];
         switch(_tabIndex)
         {
            case 0:
               var _loc2_:Boolean = Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= JieYinManager.LIMIT_LEVEL;
               _loc1_.push(LangUtil.get("CHAR_TAB_BTN_1"));
               this._panelFlags.push("prop");
               if(Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= JingMaiSource.SHOU_LI_JIAN_LIMIT_LEVEL && !SwitchController.SHOULIJIAN_OFF)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_BTN_3"));
                  this._panelFlags.push("shouLiJian");
               }
               if(_loc2_)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_BTN_JIEYIN"));
                  this._panelFlags.push("jieYin");
               }
               _loc1_.push("仙人");
               this._panelFlags.push("sage");
               _loc1_.push("灵器");
               this._panelFlags.push("lingQiSub");
               _buttonContainer.dataProvider = _loc1_;
               break;
            case 1:
               _loc1_ = [LangUtil.get("CHAR_TAB_BTN_2"),LangUtil.get("ROUQUAN_TAB_NAME")];
               this._panelFlags = ["baMen","rouQuan"];
               if(Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= KunChongManager.LIMIT_LEVEL)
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
               if(Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= LunHuiYanManager.OPEN_LEVEL)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_LUNHUIYAN"));
                  this._panelFlags.push("lunHuiYan");
               }
               _loc1_.push("白眼");
               this._panelFlags.push("byakugan");
               _buttonContainer.dataProvider = _loc1_;
               break;
            case 3:
               _loc1_ = ["角色变身卡","宠物变身卡"];
               this._panelFlags = ["roleTransformCard","petTransformCard"];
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
      
      override protected function updatePanelHandler(param1:Event) : void
      {
         if(this._panelFlags && _buttonContainer.selectedIndex >= 0 && this._panelFlags[_buttonContainer.selectedIndex] == "xianRenMode")
         {
            if(!API.dataCenter.stats || API.dataCenter.stats.level < JieYinManager.LIMIT_LEVEL)
            {
               API.ui.addNotice("很抱歉，只有到达" + JieYinManager.LIMIT_LEVEL + "级的玩家才能开启仙人模式");
            }
            else
            {
               API.ui.addNotice("暂未开启...");
            }
            _buttonContainer.selectedIndex = _panelIndex >= 0 ? _panelIndex : 0;
            return;
         }
         super.updatePanelHandler(param1);
      }
      
      override protected function getTopTabNames() : Array
      {
         var _loc1_:Array = LangUtil.get("CHARWINDOE_TAB_NAMES").split("#");
         _loc1_.push("藏品图鉴");
         return _loc1_;
      }
      
      public function setHokageCollectionData(param1:Object) : void
      {
         this.hokageCollectionData = param1;
         if(this.hokageCollectionPanel)
         {
            this.hokageCollectionPanel.setData(param1);
         }
      }
   }
}

