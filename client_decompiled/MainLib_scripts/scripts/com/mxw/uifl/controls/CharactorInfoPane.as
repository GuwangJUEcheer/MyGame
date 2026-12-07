package com.mxw.uifl.controls
{
   import com.mxw.app.AppHandler;
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.pvp.OpenPvpMode;
   import com.mxw.uifl.api.ICharactorInfoPane;
   import com.mxw.uifl.base.controls.GradientButton;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MMaskSprite;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.juedou.JueDouManager;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.controls.vip.VIPManager;
   import com.mxw.uifl.controls.yueliShenfu.YueliShenfuWindow;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class CharactorInfoPane extends Sprite implements ICharactorInfoPane
   {
      
      private static const CHAR_HEADER_WIDTH:Number = 74;
      
      private static const CHAR_HEADER_HEIGHT:Number = 73;
      
      private var _autoHpTip:MToolTipText;
      
      private var troopCaptainIcon:Sprite;
      
      private var _autoMpTip:MToolTipText;
      
      public var grageLabel:MGlowLabel;
      
      public var nameLabel:MGlowLabel;
      
      private var _pvpTip:MToolTipText;
      
      private var _vipButton:GradientButton;
      
      private var signInBtn:MButton3;
      
      public var bg:MovieClip;
      
      private var _yueliShenfuBtn:MButton3;
      
      private var _hpDragPercent:Number = 0.5;
      
      private var _vipbtn:VIPButton;
      
      private var _mpDragPercent:Number = 0.5;
      
      public var guajiBtn:GradientButton;
      
      private var _effectType:int = 0;
      
      private var _effectPopup:MPopupMenu;
      
      private var _pvpWindow:PKModePane2;
      
      public var headImage:MovieClip;
      
      public var hpDrag:MovieClip;
      
      private var giftCodeBtn:MButton3;
      
      public var hpBar:MMaskSprite;
      
      public var headMask:MovieClip;
      
      private var _pvpBtn:MButton3;
      
      private var _gaoShouBtn:GradientButton;
      
      private var hpTip:MToolTipText;
      
      private var levelTip:MToolTipText;
      
      private var mpTip:MToolTipText;
      
      public var mpDrag:MovieClip;
      
      public var mpBar:MMaskSprite;
      
      public function CharactorInfoPane()
      {
         super();
         mouseEnabled = false;
         this.bg.mouseEnabled = this.bg.mouseChildren = false;
         this.headMask.mouseEnabled = this.headMask.mouseChildren = false;
         this.nameLabel = new MGlowLabel();
         this.nameLabel.setSize(120,20);
         this.nameLabel.setPosition(73,2);
         this.nameLabel.color = 16777215;
         addChild(this.nameLabel);
         this.grageLabel = new MGlowLabel();
         this.grageLabel.setSize(42,20);
         this.grageLabel.setPosition(195,2);
         addChild(this.grageLabel);
         this.guajiBtn = new CharGuaJiButton();
         this.guajiBtn.layoutGradientTextField(52,24,5);
         this.guajiBtn.text = LangUtilUI.get("UI_24");
         this.guajiBtn.x = 43;
         this.guajiBtn.y = 51;
         addChild(this.guajiBtn);
         this.nameLabel.showTip = false;
         this.grageLabel.adjustContent = false;
         this.grageLabel.align = "right";
         this.grageLabel.color = 16747008;
         this.mpDrag.buttonMode = this.mpDrag.useHandCursor = true;
         this.hpDrag.buttonMode = this.hpDrag.useHandCursor = true;
         this.hpDrag.addEventListener(MouseEvent.MOUSE_DOWN,this.dragDownHandler,false,0,true);
         this.mpDrag.addEventListener(MouseEvent.MOUSE_DOWN,this.dragDownHandler,false,0,true);
         this.guajiBtn.addEventListener(MouseEvent.CLICK,this.guajiHandler,false,0,true);
         this.hpDrag.x = this.hpBar.x + this.hpBar.width * this._hpDragPercent - this.hpDrag.width / 2;
         this.mpDrag.x = this.mpBar.x + this.mpBar.width * this._mpDragPercent - this.mpDrag.width / 2;
         this.updateTip();
         this.giftCodeBtn = BaseUtil.getButtonBySkin(CN.GIFT_CODEBTN_SKIN);
         this.giftCodeBtn.x = Math.round(this.guajiBtn.x + 88);
         this.giftCodeBtn.y = Math.round(this.guajiBtn.y + 3);
         this.giftCodeBtn.addEventListener(MouseEvent.CLICK,this.__openPrizeCodeWidnow,false,0,true);
         addChild(this.giftCodeBtn);
         this.signInBtn = BaseUtil.getButtonBySkin(CN.SIGNINBTN_SKIN);
         this.signInBtn.x = Math.round(this.giftCodeBtn.x + 24);
         this.signInBtn.y = this.giftCodeBtn.y;
         this.signInBtn.addEventListener(MouseEvent.CLICK,this.__signIn,false,0,true);
         addChild(this.signInBtn);
         this._vipButton = new CharGuiBingButton();
         this._vipButton.layoutGradientTextField(64,5,4);
         this._vipButton.text = LangUtilUI.get("UI_62");
         this._vipButton.x = Math.round(this.signInBtn.x + 24);
         this._vipButton.y = this.giftCodeBtn.y;
         this._vipButton.addEventListener(MouseEvent.CLICK,this.clickVipBtnHandler,false,0,true);
         addChild(this._vipButton);
         this._gaoShouBtn = new CharGuiBingButton();
         this._gaoShouBtn.layoutGradientTextField(64,5,4);
         this._gaoShouBtn.text = LangUtilUI.get("UI_21");
         this._gaoShouBtn.x = this._vipButton.x;
         this._gaoShouBtn.y = this._vipButton.y + 24;
         this._gaoShouBtn.addEventListener(MouseEvent.CLICK,this.clickGaoShouBtnHandler,false,0,true);
         addChild(this._gaoShouBtn);
         this._gaoShouBtn.visible = this._vipButton.visible = false;
         MToolTipText.createToolTip(stage,this.giftCodeBtn,CN.GIFT_CODE_BTN_TIP);
         this.pvpMode = OpenPvpMode.PEACE;
         this._yueliShenfuBtn = BaseUtil.getButtonBySkin(CN.YUELIFU_UP_SKIN);
         this._yueliShenfuBtn.x = this._pvpBtn.x + this._pvpBtn.width + 1;
         this._yueliShenfuBtn.y = this._pvpBtn.y;
         this._yueliShenfuBtn.addEventListener(MouseEvent.CLICK,this.onClickShenfuBtn,false,0,true);
         addChild(this._yueliShenfuBtn);
         MToolTipText.createToolTip(PopUpMananger.stage,this._yueliShenfuBtn,LangUtil.get("YUELISHENFU_CELL_BTN_TIP"));
      }
      
      public function setMPPercent(param1:Number) : void
      {
         this._mpDragPercent = param1;
         this.mpDrag.x = this.mpBar.x + this.mpBar.width * this._mpDragPercent - this.mpDrag.width / 2;
         this.updateTip();
      }
      
      public function updateYuelishenfuVisible() : void
      {
         var _loc1_:Boolean = false;
         if(Boolean(UIConfig.yuelishenfu_status) && UIConfig.yuelishenfu_status.count != UIConfig.yuelishenfu_status.index && API.dataCenter.stats.level >= YueliShenfuWindow.LIMIT_LEVEL)
         {
            _loc1_ = true;
         }
         else
         {
            _loc1_ = false;
         }
         this._yueliShenfuBtn.visible = _loc1_;
      }
      
      private function setNameLabel(param1:String, param2:String) : void
      {
         this.nameLabel.text = param2;
         if(Boolean(param1) && param1 != param2)
         {
            MToolTipText.createToolTip(PopUpMananger.stage,this.nameLabel,param1 + "/" + param2);
         }
      }
      
      public function setMP(param1:int, param2:int) : void
      {
         var _loc3_:Number = 100 * param1 / param2;
         this.mpBar.percent = _loc3_;
         var _loc4_:String = CN.CHARACTOR_MP + "：" + param1 + "/" + param2 + " ";
         if(this.mpTip)
         {
            this.mpTip.text = _loc4_;
         }
         else
         {
            this.mpTip = MToolTipText.createToolTip(PopUpMananger.stage,this.mpBar,_loc4_);
         }
         if(_loc3_ > CharacterConfig.getInstance().auotReplyMpValue)
         {
            API.ui.content.isShowTipNoMPItems = true;
         }
      }
      
      public function setProfession(param1:String) : void
      {
      }
      
      private function updateTip() : void
      {
         var _loc1_:String = CN.replaceString(CN.CHAR_AUTO_REPLY_TIP,CN.CHARACTOR_HP,"<font color=\"#ff0000\">" + int(this._hpDragPercent * 100) + "%</font>",CN.HP_DRUG);
         if(this._autoHpTip)
         {
            this._autoHpTip.text = _loc1_;
         }
         else
         {
            this._autoHpTip = MToolTipText.createToolTip(PopUpMananger.stage,this.hpDrag,_loc1_);
         }
         _loc1_ = CN.replaceString(CN.CHAR_AUTO_REPLY_TIP,CN.CHARACTOR_MP,"<font color=\"#1e90ff\">" + int(this._mpDragPercent * 100) + "%</font>",CN.MP_DRUG);
         if(this._autoMpTip)
         {
            this._autoMpTip.text = _loc1_;
         }
         else
         {
            this._autoMpTip = MToolTipText.createToolTip(PopUpMananger.stage,this.mpDrag,_loc1_);
         }
      }
      
      public function setHPPercent(param1:Number) : void
      {
         this._hpDragPercent = param1;
         this.hpDrag.x = this.hpBar.x + this.hpBar.width * this._hpDragPercent - this.hpDrag.width / 2;
         this.updateTip();
      }
      
      private function showPvpModeViewHandler(param1:MouseEvent) : void
      {
         var _loc2_:Point = null;
         if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
         {
            return;
         }
         if(JueDouManager.getInstance().isJueDouZhong())
         {
            return;
         }
         if(!this._pvpWindow)
         {
            this._pvpWindow = new PKModePane2();
            _loc2_ = new Point(0,87);
            _loc2_ = this.localToGlobal(_loc2_);
            this._pvpWindow.x = _loc2_.x;
            this._pvpWindow.y = _loc2_.y;
         }
         if(this._pvpWindow.parent)
         {
            API.ui.content.removeChild(this._pvpWindow);
         }
         else
         {
            this._pvpWindow.setCheck(API.pvpHandler.pvpMode);
            API.ui.content.addChild(this._pvpWindow);
         }
      }
      
      public function setTroopCaptainIcon() : void
      {
         this.removeTroopCaptainIcon();
         if(API.dataCenter.isPartyLeader(API.dataCenter.stats.id))
         {
            this.troopCaptainIcon = BaseUtil.getImageText(CN.TROOPCAPTAIN_ICON) as Sprite;
            this.troopCaptainIcon.x = 210;
            this.troopCaptainIcon.y = 38;
            this.troopCaptainIcon.mouseChildren = this.troopCaptainIcon.mouseEnabled = false;
            addChild(this.troopCaptainIcon);
         }
      }
      
      private function __signIn(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.showCheckInWindow();
      }
      
      private function onClickShenfuBtn(param1:MouseEvent) : void
      {
         SwitchController.showYueliShenfuWindow();
      }
      
      private function clickVipBtnHandler(param1:MouseEvent) : void
      {
         Config.gotoKeFu();
      }
      
      public function setReplyMpAndHp(param1:Number, param2:Number) : void
      {
         this._hpDragPercent = param1 / 100;
         this._mpDragPercent = param2 / 100;
         if(this._hpDragPercent <= 0)
         {
            this.hpDrag.x = this.hpBar.x;
         }
         else if(this._hpDragPercent >= 1)
         {
            this.hpDrag.x = this.hpBar.x + this.hpBar.width - this.hpDrag.width;
         }
         else
         {
            this.hpDrag.x = this.hpBar.x + this.hpBar.width * this._hpDragPercent - this.hpDrag.width / 2;
         }
         if(this._mpDragPercent <= 0)
         {
            this.mpDrag.x = this.mpBar.x;
         }
         else if(this._mpDragPercent >= 1)
         {
            this.mpDrag.x = this.mpBar.x + this.mpBar.width - this.mpDrag.width;
         }
         else
         {
            this.mpDrag.x = this.mpBar.x + this.mpBar.width * this._mpDragPercent - this.mpDrag.width / 2;
         }
         this.updateTip();
      }
      
      public function setSignInState(param1:int) : void
      {
         this.signInBtn.enabled = param1 == 1;
      }
      
      public function removeTroopCaptainIcon() : void
      {
         if(this.troopCaptainIcon)
         {
            removeChild(this.troopCaptainIcon);
            this.troopCaptainIcon = null;
         }
      }
      
      public function setCharacterImage(param1:MovieClip) : void
      {
         if(!param1)
         {
            return;
         }
         if(Boolean(this.headImage) && Boolean(this.headImage.parent))
         {
            this.headImage.removeEventListener(MouseEvent.CLICK,this.clickHeaderHandler);
            this.headImage.parent.removeChild(this.headImage);
         }
         this.headImage = param1;
         this.headImage.mask = this.headMask;
         var _loc2_:Number = 1;
         if(this.headImage.width > CharactorInfoPane.CHAR_HEADER_WIDTH || this.headImage.height > CHAR_HEADER_HEIGHT)
         {
            _loc2_ = Math.min(CharactorInfoPane.CHAR_HEADER_WIDTH / this.headImage.width,CHAR_HEADER_HEIGHT / this.headImage.height);
         }
         this.headImage.scaleX = this.headImage.scaleY = _loc2_;
         this.headImage.x = (CharactorInfoPane.CHAR_HEADER_WIDTH - this.headImage.width) / 2;
         this.headImage.y = (CharactorInfoPane.CHAR_HEADER_HEIGHT - this.headImage.height) / 2;
         addChildAt(this.headImage,getChildIndex(this.headMask) - 1);
         this.headImage.buttonMode = this.headImage.useHandCursor = true;
         this.headImage.addEventListener(MouseEvent.CLICK,this.clickHeaderHandler);
      }
      
      private function __openPrizeCodeWidnow(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay(UIConfig.PRIZE_CODE_WIDNOW);
      }
      
      public function setData(param1:Object) : void
      {
         this.setLevel(param1.level);
         this.setProfession(param1.profession);
         this.setNameLabel(param1.accountName,param1.charName);
         this.setHP(param1.hp,param1.maxHp);
         this.setMP(param1.mp,param1.maxMp);
         this.updateYuelishenfuVisible();
      }
      
      private function clickGaoShouBtnHandler(param1:MouseEvent) : void
      {
         API.ui.content.showVipSweepWindow();
      }
      
      private function guajiHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay(UIConfig.GUA_JI_SETTING_WINDOW);
      }
      
      public function showEffectPickerWithOptions(param1:int, param2:Array) : void
      {
         if(!param2 || param2.length == 0)
         {
            return;
         }
         var labels:Array = [];
         var i:int = 0;
         while(i < param2.length)
         {
            labels.push(String(param2[i].name));
            i++;
         }
         var popup:MPopupMenu = new MPopupMenu(labels,120);
         var global:Point = this.localToGlobal(new Point(this.mouseX,this.mouseY));
         popup.x = global.x;
         popup.y = global.y;
         if(API.stage)
         {
            API.stage.addChild(popup);
         }
         else
         {
            addChild(popup);
         }
         this._effectType = param1;
         this._effectPopup = popup;
         popup.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onEffectPickerSelect,false,0,true);
      }
      
      private function onEffectPickerSelect(param1:MPopupMenuEvent) : void
      {
         if(this._effectPopup)
         {
            if(this._effectPopup.parent)
            {
               this._effectPopup.parent.removeChild(this._effectPopup);
            }
            this._effectPopup = null;
         }
         var options:Array = UIConfig.effectSwitchOptions ? UIConfig.effectSwitchOptions[this._effectType] : null;
         if(options && param1.index >= 0 && param1.index < options.length && API.client)
         {
            API.client.requestEffectSwitch(this._effectType,int(options[param1.index].value));
         }
      }
      
      private function showVipWindowHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.VIP_WINDOW);
      }
      
      public function setLevel(param1:int) : void
      {
         this.grageLabel.text = "LV." + param1;
         var _loc2_:String = CN.CHARACTOR_LEVEL + "：" + param1;
         if(this.levelTip)
         {
            this.levelTip.text = _loc2_;
         }
         else
         {
            this.levelTip = MToolTipText.createToolTip(PopUpMananger.stage,this.grageLabel,_loc2_);
         }
      }
      
      private function clickHeaderHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.CHAR_WINDOW_F);
         AppHandler.getInstance().connect();
      }
      
      public function set pvpMode(param1:int) : void
      {
         var _loc2_:String = null;
         if(Boolean(this._pvpBtn) && Boolean(this._pvpBtn.parent))
         {
            this._pvpBtn.removeEventListener(MouseEvent.CLICK,this.showPvpModeViewHandler);
            removeChild(this._pvpBtn);
         }
         if(this._pvpTip)
         {
            this._pvpTip.removeTip();
         }
         this._pvpBtn = null;
         switch(param1)
         {
            case OpenPvpMode.ALL:
               this._pvpBtn = new GloablButton();
               _loc2_ = CN.PVPBTN_ALL;
               break;
            case OpenPvpMode.FAMILY:
               this._pvpBtn = new FamillyButton();
               _loc2_ = CN.PVPBTN_FAMILY;
               break;
            case OpenPvpMode.PARTY:
               this._pvpBtn = new TroopButton();
               _loc2_ = CN.PVPBTN_PARTY;
               break;
            case OpenPvpMode.PEACE:
               this._pvpBtn = new PeaceButton();
               _loc2_ = CN.PVPBTN_PEACE;
         }
         _loc2_ += CN.PK_MODE;
         MToolTipText.createToolTip(API.stage,this._pvpBtn,_loc2_);
         this._pvpBtn.x = 0;
         this._pvpBtn.y = 64;
         addChild(this._pvpBtn);
         this._pvpBtn.enabled = Config.getPVPEnabled();
         this._pvpBtn.addEventListener(MouseEvent.CLICK,this.showPvpModeViewHandler);
         if(this._pvpWindow)
         {
            this._pvpWindow.setCheck(param1);
         }
      }
      
      public function setVipLevel(param1:int) : void
      {
         this.vipBtnVisible = param1 >= VIPManager.GUI_BING_LEVEL;
         if(!this._vipbtn)
         {
            this._vipbtn = new VIPButton();
            this._vipbtn.x = this.hpBar.x + this.hpBar.width + 2;
            this._vipbtn.y = this.hpBar.y + 2;
            addChild(this._vipbtn);
            this._vipbtn.addEventListener(MouseEvent.CLICK,this.showVipWindowHandler);
         }
         this._vipbtn.level = param1;
      }
      
      private function dragUpHandler(param1:MouseEvent) : void
      {
         PopUpMananger.stage.removeEventListener(MouseEvent.MOUSE_UP,this.dragUpHandler);
         PopUpMananger.stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.dargMoveHandler);
         var _loc2_:Sprite = param1.target as Sprite;
         _loc2_.stopDrag();
         API.ui.setReplyMpAndHp(this._hpDragPercent,this._mpDragPercent);
      }
      
      public function set vipBtnVisible(param1:Boolean) : void
      {
         this._gaoShouBtn.visible = this._vipButton.visible = param1;
      }
      
      private function dargMoveHandler(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.target as MovieClip;
         if(_loc2_ == this.hpDrag)
         {
            if(int(this.hpDrag.x) <= int(this.hpBar.x))
            {
               this._hpDragPercent = 0;
            }
            else if(int(this.hpDrag.x) >= int(this.hpBar.x + this.hpBar.width - this.hpDrag.width))
            {
               this._hpDragPercent = 1;
            }
            else
            {
               this._hpDragPercent = (this.hpDrag.x + this.hpDrag.width / 2 - this.hpBar.x) / this.hpBar.width;
            }
         }
         else if(int(this.mpDrag.x) == int(this.mpBar.x))
         {
            this._mpDragPercent = 0;
         }
         else if(int(this.mpDrag.x) == int(this.mpBar.x + this.mpBar.width - this.mpDrag.width))
         {
            this._mpDragPercent = 1;
         }
         else
         {
            this._mpDragPercent = (this.mpDrag.x + this.mpDrag.width / 2 - this.mpBar.x) / this.mpBar.width;
         }
         this.updateTip();
      }
      
      public function setHP(param1:int, param2:int) : void
      {
         var _loc3_:Number = 100 * param1 / param2;
         this.hpBar.percent = _loc3_;
         var _loc4_:String = CN.CHARACTOR_HP + "：" + param1 + "/" + param2 + " ";
         if(this.hpTip)
         {
            this.hpTip.text = _loc4_;
         }
         else
         {
            this.hpTip = MToolTipText.createToolTip(PopUpMananger.stage,this.hpBar,_loc4_);
         }
         if(_loc3_ > CharacterConfig.getInstance().auotReplyHpValue)
         {
            API.ui.content.isShowTipNoHPItems = true;
         }
      }
      
      private function dragDownHandler(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.target as MovieClip;
         if(_loc2_ == this.hpDrag)
         {
            this.hpDrag.startDrag(false,new Rectangle(this.hpBar.x,this.hpBar.y + 2,this.hpBar.width - this.hpDrag.width,0));
         }
         else
         {
            this.mpDrag.startDrag(false,new Rectangle(this.mpBar.x,this.mpBar.y + 2,this.mpBar.width - this.mpDrag.width,0));
         }
         PopUpMananger.stage.addEventListener(MouseEvent.MOUSE_UP,this.dragUpHandler);
         PopUpMananger.stage.addEventListener(MouseEvent.MOUSE_MOVE,this.dargMoveHandler);
      }
   }
}

import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
import flash.display.MovieClip;
import flash.display.Sprite;

class VIPButton extends Sprite
{
   
   private var _icon:MovieClip;
   
   private var _levelIcon:Sprite;
   
   public function VIPButton()
   {
      super();
      this._icon = new UISwfMovieClipAgent("UISwf_VIP_ButtonSkin",true).mcIgnoreLoading;
      addChild(this._icon);
      this._levelIcon = new Sprite();
      this._levelIcon.x = 28;
      addChild(this._levelIcon);
      buttonMode = useHandCursor = true;
   }
   
   private function getNumberIcon(param1:int) : Sprite
   {
      switch(param1)
      {
         case 0:
            return new Number0F();
         case 1:
            return new Number1F();
         case 2:
            return new Number2F();
         case 3:
            return new Number3F();
         case 4:
            return new Number4F();
         case 5:
            return new Number5F();
         case 6:
            return new Number6F();
         case 7:
            return new Number7F();
         case 8:
            return new Number8F();
         case 9:
            return new Number9F();
         default:
            return null;
      }
   }
   
   public function set level(param1:int) : void
   {
      var _loc2_:Sprite = null;
      var _loc3_:Sprite = null;
      while(this._levelIcon.numChildren > 0)
      {
         this._levelIcon.removeChildAt(0);
      }
      if(param1 != 0)
      {
         if(param1 < 10)
         {
            _loc2_ = this.getNumberIcon(param1);
            _loc2_.scaleX = _loc2_.scaleY = 12 / _loc2_.height;
            this._levelIcon.addChild(_loc2_);
         }
         else
         {
            _loc2_ = this.getNumberIcon(1);
            _loc2_.scaleX = _loc2_.scaleY = 12 / _loc2_.height;
            this._levelIcon.addChild(_loc2_);
            _loc3_ = this.getNumberIcon(param1 - 10);
            _loc3_.scaleX = _loc3_.scaleY = 12 / _loc3_.height;
            _loc3_.x = _loc2_.x + _loc2_.width;
            this._levelIcon.addChild(_loc3_);
         }
      }
   }
}
