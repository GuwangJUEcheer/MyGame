package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.TimerManager;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.pk.PkCharInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.controls.vip.VIPManager;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.getTimer;
   
   public class PvpPlayerPanel extends Sprite
   {
      
      private var _targetId:int;
      
      private var _countLabel:MLabel;
      
      private var _background:Sprite;
      
      private var _addCountTip:MToolTipText;
      
      private var _myPaiMingLabel:MLabel;
      
      private var _type:int;
      
      private var _playerContainer:Sprite;
      
      private var _timeLabel:MLabel;
      
      private var _clearBtn:MButton3;
      
      private var _cdTimeTip:MToolTipText;
      
      private var _tianJiaBtn:MButton3;
      
      public function PvpPlayerPanel()
      {
         super();
         this.createChildren();
      }
      
      private function overTianJiaBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = CN.replaceString(LangUtil.get("PVP_ADD_COUNT_TIP"),this.getAddTianJiaCountYuanBao());
         if(!this._addCountTip)
         {
            this._addCountTip = MToolTipText.createToolTip(API.stage,this._tianJiaBtn,_loc2_);
         }
         else
         {
            this._addCountTip.text = _loc2_;
         }
      }
      
      private function enoughTiaoZhan(param1:int) : void
      {
         var _loc2_:String = null;
         if(PvpManager.getInstance().isTiaoZhanTip)
         {
            _loc2_ = LangUtil.get("PVPPLAYERCELL_TIAOZHAN_DESC");
            FamillyPopUpWindow.popUpWindow(_loc2_,param1,this.tiaoZhan,LangUtil.get("PVPPLAYERCELL_TIAOZHAN_BUTTON"),this.viewResult,LangUtil.get("PVPPLAYERCELL_JIEGUO_BUTTON"),false,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
         }
         else if(PvpManager.getInstance().isTiaoZhan)
         {
            this.tiaoZhan(param1,true);
         }
         else
         {
            this.viewResult(param1,true);
         }
      }
      
      private function overClearBtnHandler(param1:MouseEvent) : void
      {
         if(!this._cdTimeTip)
         {
            this._cdTimeTip = MToolTipText.createToolTip(API.stage,this._clearBtn,CN.replaceString(LangUtil.get("PVP_CLEAT_CD_TIP"),this.getClearCDTimeYuanBao()));
         }
         else
         {
            this._cdTimeTip.text = CN.replaceString(LangUtil.get("PVP_CLEAT_CD_TIP"),this.getClearCDTimeYuanBao());
         }
      }
      
      public function updatePaiMing(param1:int) : void
      {
         if(!this._myPaiMingLabel)
         {
            return;
         }
         this._myPaiMingLabel.htmlText = "<font color=\'#ffffff\'>" + LangUtil.get("PVP_MY_PAIMING") + "</font><font color=\'#ff9100\'> " + param1 + "</font>";
      }
      
      public function sureToClearTimeAndTiaoZhan(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         PvpManager.getInstance().isCDTip = !param1;
         API.client.PK_killCdAndStart(this._targetId,this._type);
      }
      
      private function createChildren(param1:Event = null) : void
      {
         var _loc3_:DisplayObject = null;
         var _loc2_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_PvpUI_PaneSkin",true);
         _loc2_.w = 482;
         _loc2_.h = 198;
         this._background = _loc2_.mcIgnoreLoading;
         addChild(this._background);
         this._playerContainer = new Sprite();
         this._playerContainer.x = UIConfig.CONTENT_GAP;
         this._playerContainer.y = UIConfig.CONTENT_GAP;
         addChild(this._playerContainer);
         _loc3_ = new UISwfMovieClipAgent("UISwf_PvpUI_Line",true).mcIgnoreLoading;
         _loc3_.x = this._playerContainer.x;
         _loc3_.y = 163;
         addChild(_loc3_);
         this._myPaiMingLabel = BaseUtil.getLabel("");
         this._myPaiMingLabel.setPosition(20,_loc3_.y + 6);
         addChild(this._myPaiMingLabel);
         this._timeLabel = new MGlowLabel();
         this._timeLabel.color = 65280;
         this._timeLabel.setPosition(185,this._myPaiMingLabel.y);
         addChild(this._timeLabel);
         this._timeLabel.visible = false;
         this._clearBtn = new MArrowBtn2F();
         this._clearBtn.x = this._timeLabel.x + 40;
         this._clearBtn.y = this._myPaiMingLabel.y + 3;
         addChild(this._clearBtn);
         this._clearBtn.visible = false;
         this._clearBtn.addEventListener(MouseEvent.CLICK,this.clearTimeHandler);
         this._clearBtn.addEventListener(MouseEvent.ROLL_OVER,this.overClearBtnHandler);
         this._countLabel = BaseUtil.getLabel("");
         this._countLabel.setPosition(305,this._myPaiMingLabel.y);
         this._countLabel.width = 120;
         this._countLabel.adjustContent = false;
         addChild(this._countLabel);
         this._tianJiaBtn = new MButtonF();
         this._tianJiaBtn.text = LangUtil.get("FRIEND_SWEETEN");
         this._tianJiaBtn.width = UIConfig.btn_width_two;
         this._tianJiaBtn.y = this._countLabel.y;
         this._tianJiaBtn.x = 482 - 20 - this._tianJiaBtn.width;
         addChild(this._tianJiaBtn);
         this._tianJiaBtn.visible = VIPManager.getInstance().vipLevel >= VIPManager.CANG_KU_LEVEL;
         this._tianJiaBtn.addEventListener(MouseEvent.CLICK,this.tianJiaHandler);
         this._tianJiaBtn.addEventListener(MouseEvent.ROLL_OVER,this.overTianJiaBtnHandler);
      }
      
      public function tiaoZhan(param1:Object, param2:Boolean) : void
      {
         PvpManager.getInstance().isTiaoZhanTip = !param2;
         PvpManager.getInstance().isTiaoZhan = true;
         this._type = 0;
         this.startTiaoZhan();
      }
      
      public function tiaoZhanPlayer(param1:int) : void
      {
         this._targetId = param1;
         if(this.getCDLeftTime() > 0)
         {
            this.enoughTiaoZhan(param1);
            return;
         }
         var _loc2_:int = PvpManager.getInstance().pkInfo.pkMaxCount - PvpManager.getInstance().pkInfo.pkCount;
         if(_loc2_ > 0)
         {
            this.enoughTiaoZhan(param1);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("PVP_COUNT_USE_FINISHED"));
         }
      }
      
      private function startTiaoZhan() : void
      {
         if(this.getCDLeftTime() > 0)
         {
            this.clearTimeAndTiaoZhan();
         }
         else
         {
            API.client.PK_requestStartPk(this._targetId,this._type);
         }
      }
      
      private function getClearCDTimeYuanBao() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Pk,"common");
         if(_loc1_)
         {
            return Math.ceil(this.getCDLeftTime() / 60) * _loc1_.killCDPerMinuteNeed;
         }
         return 0;
      }
      
      public function viewResult(param1:Object, param2:Boolean) : void
      {
         PvpManager.getInstance().isTiaoZhanTip = !param2;
         PvpManager.getInstance().isTiaoZhan = false;
         this._type = 1;
         this.startTiaoZhan();
      }
      
      private function tianJiaHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         if(PvpManager.getInstance().isAddCountTip)
         {
            _loc2_ = CN.replaceString(LangUtil.get("PVP_ADD_COUNT_PRPMT"),this.getAddTianJiaCountYuanBao());
            MDialog.showCheckBoxDialog(_loc2_,false,this.sureToTianJiaCount,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
         }
         else
         {
            this.sureToTianJiaCount(true);
         }
      }
      
      private function tickCDTime() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         if(PvpManager.getInstance().pkInfo)
         {
            _loc1_ = this.getCDLeftTime();
            if(_loc1_ > 0)
            {
               _loc2_ = _loc1_ / 60;
               _loc3_ = _loc1_ % 60;
               _loc4_ = _loc2_ > 9 ? "" + _loc2_ : "0" + _loc2_;
               _loc4_ = _loc4_ + ":";
               _loc4_ = _loc4_ + (_loc3_ > 9 ? "" + _loc3_ : "0" + _loc3_);
               this._timeLabel.text = _loc4_;
            }
            else
            {
               this._clearBtn.visible = this._timeLabel.visible = false;
               TimerManager.getInstance().remove(this.tickCDTime);
            }
            this.overClearBtnHandler(null);
         }
      }
      
      private function getAddTianJiaCountYuanBao() : Number
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Pk,"common");
         if(_loc1_)
         {
            return (PvpManager.getInstance().pkInfo.pkMaxCount - _loc1_.freePkCount + 1) * _loc1_.addPkCountNeed;
         }
         return 0;
      }
      
      private function clearTimeHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         if(this._clearBtn.visible)
         {
            if(PvpManager.getInstance().isCDTip)
            {
               _loc2_ = CN.replaceString(LangUtil.get("PVP_CLEAR_CD_PRPMT"),this.getClearCDTimeYuanBao());
               MDialog.showCheckBoxDialog(_loc2_,false,this.sureToClearTime,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
            }
            else
            {
               this.sureToClearTime(true);
            }
         }
      }
      
      public function sureToClearTime(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         PvpManager.getInstance().isCDTip = !param1;
         API.client.PK_requestKillCd();
      }
      
      public function updatePkInfo(param1:PkCharInfo) : void
      {
         if(!this._myPaiMingLabel)
         {
            return;
         }
         var _loc2_:int = param1.pkMaxCount - param1.pkCount;
         this._countLabel.htmlText = CN.replaceString(LangUtil.get("PVP_TIAOZHAN_COUNT")," " + _loc2_ + " ");
         var _loc3_:int = this.getCDLeftTime();
         if(_loc3_ > 0)
         {
            this._clearBtn.visible = this._timeLabel.visible = true;
            TimerManager.getInstance().add(this.tickCDTime);
         }
         else
         {
            this._clearBtn.visible = this._timeLabel.visible = false;
            TimerManager.getInstance().remove(this.tickCDTime);
         }
         this.overTianJiaBtnHandler(null);
      }
      
      private function getCDLeftTime() : Number
      {
         return int(PvpManager.getInstance().pkInfo.pkCDSeconds - (getTimer() - PvpManager.getInstance().pvpAppStartTime) / 1000);
      }
      
      public function updateCandidates(param1:Array) : void
      {
         var _loc4_:PvpPlayerCell = null;
         var _loc5_:PvpPlayerCell = null;
         if(!this._myPaiMingLabel)
         {
            return;
         }
         while(this._playerContainer.numChildren > 0)
         {
            _loc4_ = this._playerContainer.removeChildAt(0) as PvpPlayerCell;
            _loc4_.destroy();
         }
         param1.sortOn("pkLevel",Array.NUMERIC | Array.DESCENDING);
         var _loc2_:int = param1 ? int(param1.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc5_ = new PvpPlayerCell(this.tiaoZhanPlayer);
            _loc5_.setData(param1[_loc3_]);
            _loc5_.x = _loc3_ * 90 + 14;
            this._playerContainer.addChild(_loc5_);
            _loc3_++;
         }
      }
      
      public function destroy() : void
      {
         TimerManager.getInstance().remove(this.tickCDTime);
      }
      
      private function clearTimeAndTiaoZhan() : void
      {
         var _loc1_:String = null;
         if(this._clearBtn.visible)
         {
            if(PvpManager.getInstance().isCDTip)
            {
               _loc1_ = CN.replaceString(LangUtil.get("PVP_CLEAR_CD_PRPMT"),this.getClearCDTimeYuanBao());
               MDialog.showCheckBoxDialog(_loc1_,false,this.sureToClearTimeAndTiaoZhan,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
            }
            else
            {
               this.sureToClearTimeAndTiaoZhan(true);
            }
         }
      }
      
      public function sureToTianJiaCount(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         PvpManager.getInstance().isAddCountTip = !param1;
         API.client.PK_requestAddPkCount();
      }
   }
}

