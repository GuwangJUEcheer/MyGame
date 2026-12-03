package com.mxw.uifl.controls.smallMap
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.bounty.BountyIconButton;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.pvp.PvpManager;
   import com.mxw.uifl.controls.tower.TowerIconButton;
   import com.mxw.uifl.controls.worldBoss.WorldBossIconButton;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import com.mxw.uifl.controls.yueliShenfu.YueliShenfuCell;
   import com.mxw.uifl.controls.yueliShenfu.YueliShenfuWindow;
   import com.mxw.uifl.events.WangBossWindowEvent;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   
   public class SmallMapButtonBox extends MUIComponent
   {
      
      private static const CUSTOM_ACTIVITY_ICON_MIN_LEVEL:int = 1;
      
      private var _skillBookBtn:MButton3;
      
      private var _stoneBtn:MButton3;
      
      private var _treasureBoxBtn:MButton3;
      
      private var _jingHuaBtn:JingHualuCell;
      
      private var _xinFuBtn:MButton3;
      
      private var _yizhiBtn:MButton3;
      
      private var _taobaoBtn:ProgramButton;
      
      private var _xfStatus:Object;
      
      private var _famillyPetBtn:ProgramButton;
      
      private var _equipStrengthBtn:MButton3;
      
      private var _bossBtn:MButton3;
      
      private var _worldBossBtn:WorldBossIconButton;
      
      private var _towerBtn:TowerIconButton;
      
      private var _bountyBtn:BountyIconButton;
      
      private var _pvpBtn:ProgramButton;
      
      private var _auctionBtn:WorldBossIconButton;
      
      private var _feedbackBtn:WorldBossIconButton;
      
      private var _paiHangPrizeBtn:ProgramButton;
      
      private var _yueliShenfuCell:YueliShenfuCell;
      
      public function SmallMapButtonBox()
      {
         super();
      }
      
      private function getJingHuaHandler(param1:MSpriteEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.WAISAI_TUIJIAN_WINDOW);
      }
      
      public function updateYuelishenfuVisible() : void
      {
         var _loc1_:Boolean = false;
         if(UIConfig.yuelishenfu_status && UIConfig.yuelishenfu_status.count != UIConfig.yuelishenfu_status.index && API.dataCenter.stats.level >= YueliShenfuWindow.LIMIT_LEVEL)
         {
            _loc1_ = true;
         }
         else
         {
            _loc1_ = false;
         }
         if(_loc1_)
         {
            if(!this._yueliShenfuCell)
            {
               this._yueliShenfuCell = new YueliShenfuCellF();
               this._yueliShenfuCell.y = 4;
               MToolTipText.createToolTip(API.stage,this._yueliShenfuCell,LangUtil.get("YUELISHENFU_WINDOW_TITLE"));
               addChild(this._yueliShenfuCell);
               this.invalidateLayout();
            }
         }
         else
         {
            if(Boolean(this._yueliShenfuCell) && Boolean(this._yueliShenfuCell.parent))
            {
               removeChild(this._yueliShenfuCell);
               this.invalidateLayout();
            }
            this._yueliShenfuCell = null;
         }
      }
      
      public function onCooperatorItem(param1:int) : void
      {
         if(!this._jingHuaBtn && Config.waiSaiJingHua)
         {
            this._jingHuaBtn = new JingHualuCell();
            this._jingHuaBtn.width = 44;
            this._jingHuaBtn.buttonMode = this._jingHuaBtn.useHandCursor = true;
            addChild(this._jingHuaBtn);
            this._jingHuaBtn.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.getJingHuaHandler);
            MToolTipText.createToolTip(API.stage,this._jingHuaBtn,LangUtil.get("WAISAI_TITLE"));
            this.invalidateLayout();
         }
         if(this._jingHuaBtn)
         {
            this._jingHuaBtn.setCellValue(param1);
         }
      }
      
      private function treasureBoxHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.showTreasureBoxWindow();
         if(API.ui.content.treasureBoxWindow)
         {
            API.ui.content.treasureBoxWindow.setSongguoData();
         }
      }
      
      public function onLevelChanged() : void
      {
         this.updateCustomActivityIconVisibility();
         this.showYiZhiButton();
         this.showPvpButton();
      }
      
      private function removePaiHangPrizeBtn() : void
      {
         if(Boolean(this._paiHangPrizeBtn) && Boolean(this._paiHangPrizeBtn.parent))
         {
            removeChild(this._paiHangPrizeBtn);
            this.invalidateLayout();
         }
         this._paiHangPrizeBtn = null;
      }
      
      private function clickXinFuBtnHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay(UIConfig.PRIZE_WINDOW_F);
         if(Boolean(API.ui.content.prizeWindow) && Boolean(API.ui.content.prizeWindow.parent))
         {
            API.ui.content.prizeWindow.changeUpdateXinFuTab();
         }
      }
      
      private function skillBookHandler(param1:MouseEvent) : void
      {
         API.ui.content.showEquipUpgradeWindow();
      }
      
      public function onCzHuodong_updateXfStatus(param1:Object) : void
      {
         if(!param1 || Config.FORBID_XIAOFEI)
         {
            return;
         }
         this._xfStatus = param1;
         if(this._xfStatus.active == 1)
         {
            if(!this._xinFuBtn)
            {
               this._xinFuBtn = BaseUtil.getButtonBySkin(CN.XINFUBUTTON_SKIN);
               this._xinFuBtn.width = 55;
               addChild(this._xinFuBtn);
               this.invalidateLayout();
               this._xinFuBtn.addEventListener(MouseEvent.CLICK,this.clickXinFuBtnHandler);
            }
         }
         else
         {
            if(Boolean(this._xinFuBtn) && Boolean(this._xinFuBtn.parent))
            {
               this._xinFuBtn.removeEventListener(MouseEvent.CLICK,this.clickXinFuBtnHandler);
               removeChild(this._xinFuBtn);
               this.invalidateLayout();
            }
            this._xinFuBtn = null;
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         if(!Config.FORBID_XIAOFEI)
         {
            this._treasureBoxBtn = new SmallMapTreasureBoxBtnF();
            addChild(this._treasureBoxBtn);
            MToolTipText.createToolTip(API.stage,this._treasureBoxBtn,CN.SMALL_MAP_TREASURE_BOX_BTN_TIP);
            this._treasureBoxBtn.addEventListener(MouseEvent.CLICK,this.treasureBoxHandler,false,0,true);
         }
         this._skillBookBtn = new SmallMapSkillBookBtnF();
         addChild(this._skillBookBtn);
         this._skillBookBtn.addEventListener(MouseEvent.CLICK,this.skillBookHandler,false,0,true);
         this._stoneBtn = new SmallMapStoneBtnF();
         addChild(this._stoneBtn);
         this._stoneBtn.addEventListener(MouseEvent.CLICK,this.stoneHandler,false,0,true);
         this._equipStrengthBtn = new SmallMapEquipStrengthBtnF();
         addChild(this._equipStrengthBtn);
         this._equipStrengthBtn.addEventListener(MouseEvent.CLICK,this.equipStrengthHandler,false,0,true);
         this._bossBtn = new BossBtnF();
         addChild(this._bossBtn);
         this._bossBtn.addEventListener(MouseEvent.CLICK,this.zhengHandler,false,0,true);
         this._worldBossBtn = new WorldBossIconButton();
         this._worldBossBtn.y = 4;
         addChild(this._worldBossBtn);
         this._worldBossBtn.addEventListener(MouseEvent.CLICK,this.worldBossHandler,false,0,true);
         this._towerBtn = new TowerIconButton();
         this._towerBtn.y = 4;
         addChild(this._towerBtn);
         this._towerBtn.addEventListener(MouseEvent.CLICK,this.towerHandler,false,0,true);
         this._bountyBtn = new BountyIconButton();
         this._bountyBtn.y = 4;
         addChild(this._bountyBtn);
         this._bountyBtn.addEventListener(MouseEvent.CLICK,this.bountyHandler,false,0,true);
         this._auctionBtn = new WorldBossIconButton("auction-v2");
         this._auctionBtn.y = 4;
         this._auctionBtn.addEventListener(MouseEvent.CLICK,this.auctionHandler,false,0,true);
         addChild(this._auctionBtn);
         MToolTipText.createToolTip(API.stage,this._auctionBtn,"竞拍行");
         this._feedbackBtn = new WorldBossIconButton("feedback");
         this._feedbackBtn.y = 4;
         this._feedbackBtn.addEventListener(MouseEvent.CLICK,this.feedbackHandler,false,0,true);
         addChild(this._feedbackBtn);
         MToolTipText.createToolTip(API.stage,this._feedbackBtn,"反馈BUG");
         this.createTaoBaoBtn();
         this.invalidateLayout();
         MToolTipText.createToolTip(API.stage,this._bossBtn,CN.SMALL_MAP_BOSS_BTN_TIP);
         MToolTipText.createToolTip(API.stage,this._worldBossBtn,"世界BOSS");
         MToolTipText.createToolTip(API.stage,this._towerBtn,"通天塔");
         MToolTipText.createToolTip(API.stage,this._bountyBtn,"叛忍悬赏");
         MToolTipText.createToolTip(API.stage,this._equipStrengthBtn,CN.SMALL_MAP_EQUIP_STRENGTH_BTN_TIP);
         MToolTipText.createToolTip(API.stage,this._stoneBtn,CN.SMALL_MAP_STONE_BTN_TIP);
         MToolTipText.createToolTip(API.stage,this._skillBookBtn,CN.EQUIP_UPGRADE_WINDOW_TITLE);
         this.updateCustomActivityIconVisibility();
      }
      
      private function updateCustomActivityIconVisibility() : void
      {
         var canShow:Boolean = Boolean(API.dataCenter) && Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= CUSTOM_ACTIVITY_ICON_MIN_LEVEL;
         if(this._worldBossBtn)
         {
            this._worldBossBtn.visible = canShow;
         }
         if(this._towerBtn)
         {
            this._towerBtn.visible = canShow;
         }
         if(this._bountyBtn)
         {
            this._bountyBtn.visible = canShow;
         }
         this.invalidateLayout();
      }
      
      private function showYiZhiButton() : void
      {
         if(API.dataCenter.stats.level >= YiZhiManager.LIMIT_LEVEL)
         {
            if(!this._yizhiBtn)
            {
               this._yizhiBtn = new YizhiBtnF();
               this._yizhiBtn.addEventListener(MouseEvent.CLICK,this.onClickYiZhi,false,0,true);
               MToolTipText.createToolTip(API.stage,this._yizhiBtn,LangUtil.get("YIZHI_BUTTON_TOOLTIP"));
               addChild(this._yizhiBtn);
               this.invalidateLayout();
            }
         }
         else
         {
            if(Boolean(this._yizhiBtn) && Boolean(this._yizhiBtn.parent))
            {
               removeChild(this._yizhiBtn);
               this.invalidateLayout();
            }
            this._yizhiBtn = null;
         }
      }
      
      private function stoneHandler(param1:MouseEvent) : void
      {
         API.ui.content.showStoneWindow();
      }
      
      private function removeBtn(param1:DisplayObject) : void
      {
         if(Boolean(param1) && Boolean(param1.parent))
         {
            removeChild(param1);
            this.invalidateLayout();
         }
         param1 = null;
      }
      
      private function zhengHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc2_:WangBossWindowEvent = new WangBossWindowEvent(WangBossWindowEvent.REQUEST_DATA);
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function onTaoBaoHandler(param1:MouseEvent) : void
      {
         var _loc2_:MDialog = MDialog.showMessageDialog(LangUtil.get("TAOBAO_TENYEARS_LINGQU"),PopUpMananger.stage,this.__sure,true,MDialog.OK | MDialog.CANCEL);
         _loc2_.okBtnTxt = LangUtil.get("KILLDASHEWAN_BTN_TXT");
      }
      
      private function worldBossHandler(param1:MouseEvent) : void
      {
         if(API.dataCenter.channelId != 1)
         {
            API.ui.addNotice("请切换到1线后再打开世界Boss界面!");
            return;
         }
         API.ui.content.setDOShow(UIConfig.WORLD_BOSS_WINDOW,true);
         if(API.ui.content.worldBossWindow)
         {
            try
            {
               API.ui.content.worldBossWindow.applyLocalConfigFallback();
            }
            catch(error:Error)
            {
            }
         }
         API.client.requestWorldBossPanel();
      }
      
      private function towerHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.setDOShow(UIConfig.TOWER_WINDOW,true);
         API.client.requestTowerPanel();
      }
      
      private function bountyHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.setDOShow(UIConfig.BOUNTY_WINDOW,true);
         API.client.requestBountyList(0,"",0);
      }
      
      public function invalidateLayout() : void
      {
         callLater(this.updateLayout);
      }
      
      public function showHaiPangPrizeButton(param1:Boolean) : void
      {
         if(param1)
         {
            if(!this._paiHangPrizeBtn)
            {
               this._paiHangPrizeBtn = new ProgramButton();
               this._paiHangPrizeBtn.width = 44;
               this._paiHangPrizeBtn.style = {"upSkin":"UISwf_PaiMing_Button"};
               addChild(this._paiHangPrizeBtn);
               this._paiHangPrizeBtn.addEventListener(MouseEvent.CLICK,this.getPaiHangPrizeHandler);
               MToolTipText.createToolTip(API.stage,this._paiHangPrizeBtn,LangUtil.get("PVP_PAIHANG_PRIZEBUTTON_TIP"));
               this.invalidateLayout();
            }
         }
         else
         {
            this.removePaiHangPrizeBtn();
         }
      }
      
      private function famillyPetHandler(param1:MouseEvent) : void
      {
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         API.client.requestEnterBanghuiBossMap();
      }
      
      private function createTaoBaoBtn() : void
      {
         if(Config.partner == "taobao" && Config.patnerUrl == "celebration")
         {
            this._taobaoBtn = new ProgramButton();
            this._taobaoBtn.style = {"upSkin":"UISwf_SmallMapButton_taoBaoBtn1"};
            this._taobaoBtn.width = 51;
            addChild(this._taobaoBtn);
            MToolTipText.createToolTip(API.stage,this._taobaoBtn,LangUtil.get("PRIZE_VIEW_BAR_CLICK_LINGQU_JIANGLI"));
            this._taobaoBtn.addEventListener(MouseEvent.CLICK,this.onTaoBaoHandler,false,0,true);
         }
      }
      
      private function updateLayout() : void
      {
         var _loc5_:DisplayObject = null;
         var _loc1_:Array = [this._treasureBoxBtn,this._skillBookBtn,this._stoneBtn,this._equipStrengthBtn,this._bossBtn,this._worldBossBtn,this._towerBtn,this._bountyBtn,this._xinFuBtn,this._yizhiBtn,this._yueliShenfuCell,this._pvpBtn,this._auctionBtn,this._feedbackBtn,this._paiHangPrizeBtn,this._jingHuaBtn,this._famillyPetBtn,this._taobaoBtn];
         var _loc2_:Number = 0;
         var _loc3_:int = int(_loc1_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _loc1_[_loc4_];
            if(Boolean(_loc5_) && Boolean(_loc5_.parent) && _loc5_.visible)
            {
               _loc5_.x = _loc2_ - _loc5_.width;
               _loc2_ = _loc5_.x;
            }
            _loc4_++;
         }
      }
      
      public function updateYuelishenfuData(param1:int) : void
      {
         if(this._yueliShenfuCell)
         {
            this._yueliShenfuCell.setCellValue(param1);
         }
      }
      
      private function enterJingJiChangHandler(param1:MouseEvent) : void
      {
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         PvpManager.getInstance().showPvpWindow();
      }
      
      private function auctionHandler(param1:MouseEvent) : void
      {
         API.ui.content.showAuctionWindow();
      }
      
      private function feedbackHandler(param1:MouseEvent) : void
      {
         var url:String = "https://docs.qq.com/smartsheet/DS0taZUJNWk9ZRUxt?viewId=fv1";
         var opened:Boolean = false;
         try
         {
            if(ExternalInterface.available)
            {
               opened = ExternalInterface.call("openNarutoTopLink",url,"_blank") === true;
            }
         }
         catch(error:Error)
         {
         }
         if(!opened)
         {
            navigateToURL(new URLRequest(url),"_blank");
         }
      }
      
      private function onClickYiZhi(param1:MouseEvent) : void
      {
         SwitchController.showYiZhiPackWindow();
      }
      
      private function getPaiHangPrizeHandler(param1:MouseEvent) : void
      {
         API.client.PK_gainPaiHangPrize();
      }
      
      private function equipStrengthHandler(param1:MouseEvent) : void
      {
         API.ui.content.showEquipStrengthWindow();
      }
      
      public function showFamillyPetButton(param1:Boolean) : void
      {
         if(param1)
         {
            if(!this._famillyPetBtn)
            {
               this._famillyPetBtn = new ProgramButton();
               this._famillyPetBtn.width = 44;
               this._famillyPetBtn.style = {"upSkin":"UISwf_FamillyPet_Button"};
               addChild(this._famillyPetBtn);
               this._famillyPetBtn.addEventListener(MouseEvent.CLICK,this.famillyPetHandler);
               MToolTipText.createToolTip(API.stage,this._famillyPetBtn,LangUtil.get("FAMILLY_PET"));
               this.invalidateLayout();
            }
         }
         else
         {
            this.removeBtn(this._famillyPetBtn);
         }
      }
      
      private function __sure(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            API.client.requestGainMay7thGift();
         }
      }
      
      private function showPvpButton() : void
      {
         if(API.dataCenter.stats.level >= PvpManager.PVP_ENTER_LEVEL && PvpManager.getInstance().isOpen)
         {
            if(!this._pvpBtn)
            {
               this._pvpBtn = new ProgramButton();
               this._pvpBtn.width = 42;
               this._pvpBtn.y = 4;
               this._pvpBtn.style = {"upSkin":"UISwf_PvpIcon_Image"};
               this._pvpBtn.addEventListener(MouseEvent.CLICK,this.enterJingJiChangHandler,false,0,true);
               MToolTipText.createToolTip(API.stage,this._pvpBtn,LangUtil.get("PVP_JINGJICHANG"));
               addChild(this._pvpBtn);
               this.invalidateLayout();
            }
         }
         else
         {
            if(Boolean(this._pvpBtn) && Boolean(this._pvpBtn.parent))
            {
               removeChild(this._pvpBtn);
               this.invalidateLayout();
            }
            this._pvpBtn = null;
         }
      }
   }
}

