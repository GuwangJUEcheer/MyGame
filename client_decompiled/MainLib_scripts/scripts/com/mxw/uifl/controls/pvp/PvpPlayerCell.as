package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.pk.PkCandidate;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class PvpPlayerCell extends Sprite
   {
      
      private var _paiMingLabel:MLabel;
      
      private var _headerSkin:MovieClip;
      
      private var _overSkin:MovieClip;
      
      private var _callBackFun:Function;
      
      private var _jianIcon:MovieClip;
      
      private var _nameLabel:MLabel;
      
      private var _pkData:PkCandidate;
      
      private var _levelLabel:MLabel;
      
      private var _portraitHead:PortraitHead;
      
      public function PvpPlayerCell(param1:Function)
      {
         super();
         this._callBackFun = param1;
         var _loc2_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_PvpUI_HeaderSkin",true);
         this._headerSkin = _loc2_.mcIgnoreLoading;
         this._headerSkin.y = 28;
         addChild(this._headerSkin);
         this.createChildren(null);
      }
      
      public function destroy() : void
      {
         if(Boolean(this._jianIcon) && Boolean(this._jianIcon.parent))
         {
            removeChild(this._jianIcon);
         }
         this._jianIcon = null;
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function tiaoZhanHandler(param1:MouseEvent) : void
      {
         if(this._pkData)
         {
            this._callBackFun(this._pkData.charId);
         }
      }
      
      private function getTipString() : String
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Pk,"paihangPrize");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,[this._pkData.pkLevel]);
         var _loc2_:String = "";
         if(_loc1_)
         {
            _loc2_ = CN.replaceString(LangUtil.get("PVP_PAIMING_TIP"),this._pkData.pkLevel,_loc1_.yueli);
         }
         _loc2_ += "<br>";
         return _loc2_ + CN.replaceString(LangUtil.get("PVP_PROPS_TIP"),this._pkData.atk,this._pkData.def,this._pkData.bsk,this._pkData.avd,this._pkData.atkspeed,this._pkData.wlkspeed);
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(this._overSkin)
         {
            this._overSkin.visible = false;
         }
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         if(!this._overSkin)
         {
            this._overSkin = new UISwfMovieClipAgent("UISwf_PvpUI_HeaderOverSkin",true).mcIgnoreLoading;
            this._overSkin.mouseChildren = this._overSkin.mouseEnabled = false;
            this._overSkin.width = this._headerSkin.width;
            this._overSkin.height = this._headerSkin.height;
            this._overSkin.x = this._headerSkin.x;
            this._overSkin.y = this._headerSkin.y;
            addChildAt(this._overSkin,1);
         }
         this._overSkin.visible = true;
      }
      
      private function createChildren(param1:Event) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = new UISwfMovieClipAgent("UISwf_PvpUI_NameSkin",true).mcIgnoreLoading;
         _loc2_.x = (this._headerSkin.width - _loc2_.width) / 2;
         _loc2_.y = this._headerSkin.y + this._headerSkin.height - _loc2_.height + 10;
         addChild(_loc2_);
         this._paiMingLabel = BaseUtil.getLabel("");
         this._paiMingLabel.adjustContent = false;
         this._paiMingLabel.setPosition(_loc2_.x,_loc2_.y);
         this._paiMingLabel.width = _loc2_.width;
         this._paiMingLabel.align = "center";
         addChild(this._paiMingLabel);
         this._nameLabel = BaseUtil.getLabel("",UIConfig.UI_YELLOW);
         this._nameLabel.adjustContent = false;
         this._nameLabel.y = this._paiMingLabel.y + 20;
         this._nameLabel.width = this._headerSkin.width;
         this._nameLabel.align = "center";
         addChild(this._nameLabel);
         this._levelLabel = BaseUtil.getLabel("",UIConfig.UI_WHITE);
         this._levelLabel.adjustContent = false;
         this._levelLabel.y = this._nameLabel.y + 20;
         this._levelLabel.width = this._headerSkin.width;
         this._levelLabel.align = "center";
         addChild(this._levelLabel);
      }
      
      public function setData(param1:PkCandidate) : void
      {
         if(param1)
         {
            this._pkData = param1;
            this._portraitHead = new PortraitHead();
            this._portraitHead.skin = this._pkData.face;
            this._portraitHead.x = this._headerSkin.x + (this._headerSkin.width - this._portraitHead.width) / 2;
            this._portraitHead.y = this._headerSkin.y + (this._headerSkin.height - this._portraitHead.height) / 2;
            this._portraitHead.buttonMode = this._portraitHead.useHandCursor = true;
            addChild(this._portraitHead);
            MToolTipText.createToolTip(API.stage,this._portraitHead,this.getTipString());
            this._portraitHead.addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
            this._portraitHead.addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
            this._portraitHead.addEventListener(MouseEvent.CLICK,this.tiaoZhanHandler,false,0,true);
            this._paiMingLabel.text = this._pkData.pkLevel + "";
            this._nameLabel.text = this._pkData.name;
            this._levelLabel.text = LangUtil.get("FAMILLY_GONGXIAN_WINDOW_LEVEL") + this._pkData.playerLevel;
            if(this._pkData.inBattle)
            {
               this._jianIcon = new UISwfMovieClipAgent("UISwf_Pvp_Jian",true).mcIgnoreLoading;
               this._jianIcon.y = -2;
               this._jianIcon.x = (this._headerSkin.width - 38) / 2;
               addChild(this._jianIcon);
            }
         }
      }
   }
}

